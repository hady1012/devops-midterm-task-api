#!/usr/bin/env bash
# End-to-end check of the Compose stack (API + PostgreSQL):
#   1. build + start, wait until both healthchecks pass
#   2. API /health and PostgreSQL connectivity (pg_isready + psql)
#   3. create a task through the API and confirm it is stored in PostgreSQL
#   4. `docker compose down` (WITHOUT -v) and `up` again
#   5. confirm the task is still there -> this run's named volume persists data
#
# Every run uses its own Compose project (task-api-smoke-<run id>), so it never
# touches a developer's `task-api` stack or its data. Cleanup removes only the
# containers, network and volume of that project.
#
# Usage: ./scripts/compose_smoke_test.sh
#   SMOKE_RUN_ID=<id> fixed run id (default: timestamp + PID); the project
#                     name is task-api-smoke-<id>
#   CLEANUP=0         keep this run's stack and volume for inspection (default 1)
#   SKIP_BUILD=1      reuse an already built task-api:local image
set -euo pipefail

cd "$(dirname "$0")/.."

RUN_ID="${SMOKE_RUN_ID:-$(date +%s)-$$}"
# Compose project names allow only lowercase letters, digits, '-' and '_'.
PROJECT="$(printf 'task-api-smoke-%s' "$RUN_ID" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_-' '-')"
dc() { docker compose -p "$PROJECT" "$@"; }

API_URL="http://127.0.0.1:${API_PORT:-8000}"
DB_USER="${POSTGRES_USER:-taskuser}"
DB_NAME="${POSTGRES_DB:-taskdb}"
TITLE="persistence-check-${RUN_ID}"

log() { printf '\n==> %s\n' "$*"; }
fail() { printf '\nFAIL: %s\n' "$*" >&2; dc ps >&2 || true; dc logs --tail=50 >&2 || true; exit 1; }

# The pgdata volume of THIS project, found by Compose labels (not a fixed name).
project_volume() {
  docker volume ls -q \
    --filter "label=com.docker.compose.project=${PROJECT}" \
    --filter "label=com.docker.compose.volume=pgdata"
}

finish() {
  if [ "${CLEANUP:-1}" = "1" ]; then
    log "Cleanup: removing only project '$PROJECT' (containers, network, volume)"
    dc down -v --remove-orphans
  else
    log "CLEANUP=0: kept project '$PROJECT' (remove with: docker compose -p $PROJECT down -v)"
  fi
}
trap finish EXIT

wait_for_api() {
  for _ in $(seq 1 30); do
    if curl -fsS "$API_URL/health" >/dev/null 2>&1; then return 0; fi
    sleep 2
  done
  fail "API did not become healthy at $API_URL"
}

BUILD_FLAG="--build"
[ "${SKIP_BUILD:-0}" = "1" ] && BUILD_FLAG="--no-build"

log "Build and start stack (project: $PROJECT)"
dc up -d "$BUILD_FLAG" --wait || fail "stack did not become healthy"
dc ps

log "Check PostgreSQL healthcheck status"
db_health="$(docker inspect --format '{{.State.Health.Status}}' "$(dc ps -q db)")"
[ "$db_health" = "healthy" ] || fail "db health is '$db_health'"
echo "db: $db_health"
dc exec -T db pg_isready -U "$DB_USER" -d "$DB_NAME"

log "Check API /health"
wait_for_api
curl -fsS "$API_URL/health"; echo

log "Create task '$TITLE' through the API"
created="$(curl -fsS -X POST "$API_URL/tasks" -H 'Content-Type: application/json' \
  -d "{\"title\":\"$TITLE\"}")"
echo "$created"
echo "$created" | grep -q "\"title\":\"$TITLE\"" || fail "unexpected POST response"

log "Confirm the row is stored in PostgreSQL (not SQLite)"
rows="$(dc exec -T db psql -U "$DB_USER" -d "$DB_NAME" -tA \
  -c "SELECT count(*) FROM tasks WHERE title = '$TITLE';")"
[ "$rows" = "1" ] || fail "expected 1 row in PostgreSQL, got '$rows'"
echo "rows in postgres: $rows"

log "docker compose down (volume kept)"
volume_before="$(project_volume)"
[ -n "$volume_before" ] || fail "no pgdata volume found for project '$PROJECT'"
dc down
volume_after="$(project_volume)"
[ "$volume_after" = "$volume_before" ] || fail "named volume '$volume_before' was removed"
echo "volume $volume_after still exists"

log "docker compose up again"
dc up -d --no-build --wait || fail "stack did not become healthy after restart"
wait_for_api

log "Confirm task survived down/up"
curl -fsS "$API_URL/tasks" | grep -q "\"title\":\"$TITLE\"" \
  || fail "task '$TITLE' missing after restart - data was not persisted"
curl -fsS "$API_URL/tasks"; echo

log "PASS: Docker + PostgreSQL + persistence checks succeeded (project: $PROJECT)"
