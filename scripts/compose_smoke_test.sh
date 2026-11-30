#!/usr/bin/env bash
# End-to-end check of the Compose stack (API + PostgreSQL):
#   1. build + start, wait until both healthchecks pass
#   2. API /health and PostgreSQL connectivity (pg_isready + psql)
#   3. create a task through the API and confirm it is stored in PostgreSQL
#   4. `docker compose down` (WITHOUT -v) and `up` again
#   5. confirm the task is still there -> named volume persists data
#
# Usage: ./scripts/compose_smoke_test.sh
#   CLEANUP=1    also removes containers and the volume at the end (used in CI).
#   SKIP_BUILD=1 reuse an already built task-api:local image.
set -euo pipefail

cd "$(dirname "$0")/.."

API_URL="http://127.0.0.1:${API_PORT:-8000}"
DB_USER="${POSTGRES_USER:-taskuser}"
DB_NAME="${POSTGRES_DB:-taskdb}"
TITLE="persistence-check-$(date +%s)"

log() { printf '\n==> %s\n' "$*"; }
fail() { printf '\nFAIL: %s\n' "$*" >&2; docker compose ps >&2 || true; docker compose logs --tail=50 >&2 || true; exit 1; }

finish() {
  if [ "${CLEANUP:-0}" = "1" ]; then
    log "Cleanup: docker compose down -v"
    docker compose down -v --remove-orphans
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

log "Build and start stack"
docker compose up -d "$BUILD_FLAG" --wait || fail "stack did not become healthy"
docker compose ps

log "Check PostgreSQL healthcheck status"
db_health="$(docker inspect --format '{{.State.Health.Status}}' "$(docker compose ps -q db)")"
[ "$db_health" = "healthy" ] || fail "db health is '$db_health'"
echo "db: $db_health"
docker compose exec -T db pg_isready -U "$DB_USER" -d "$DB_NAME"

log "Check API /health"
wait_for_api
curl -fsS "$API_URL/health"; echo

log "Create task '$TITLE' through the API"
created="$(curl -fsS -X POST "$API_URL/tasks" -H 'Content-Type: application/json' \
  -d "{\"title\":\"$TITLE\"}")"
echo "$created"
echo "$created" | grep -q "\"title\":\"$TITLE\"" || fail "unexpected POST response"

log "Confirm the row is stored in PostgreSQL (not SQLite)"
rows="$(docker compose exec -T db psql -U "$DB_USER" -d "$DB_NAME" -tA \
  -c "SELECT count(*) FROM tasks WHERE title = '$TITLE';")"
[ "$rows" = "1" ] || fail "expected 1 row in PostgreSQL, got '$rows'"
echo "rows in postgres: $rows"

log "docker compose down (volume kept)"
docker compose down
docker volume inspect task-api_pgdata --format 'volume {{.Name}} still exists' \
  || fail "named volume was removed"

log "docker compose up again"
docker compose up -d --wait || fail "stack did not become healthy after restart"
wait_for_api

log "Confirm task survived down/up"
curl -fsS "$API_URL/tasks" | grep -q "\"title\":\"$TITLE\"" \
  || fail "task '$TITLE' missing after restart - data was not persisted"
curl -fsS "$API_URL/tasks"; echo

log "PASS: Docker + PostgreSQL + persistence checks succeeded"
