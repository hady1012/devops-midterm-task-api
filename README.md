# Task API — DevOps Midterm 2.0

FastAPI task management with local SQLite, PostgreSQL in Compose, and automated verification in GitHub Actions.

## Prerequisites
Python 3.11+; Git; Ubuntu on WSL2 or Linux; Docker for later assignment steps.
Run all shell commands from the project root in Ubuntu; use VS Code for editing.

## First run (Ubuntu terminal)
```bash
git clone https://github.com/hady1012/devops-midterm-task-api.git
cd devops-midterm-task-api
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements-dev.txt
python -m uvicorn app.main:app --reload
```
Visit http://127.0.0.1:8000/docs and http://127.0.0.1:8000/health .
First run creates `data/tasks.db` (SQLite). Stop server with Ctrl+C.

## Seed data (optional)
In a *second* terminal inside the root, with venv active:
```bash
python -m app.seed
```
Seed is idempotent based on title; repeats do not add duplicates.

## Tests and lint
```bash
python -m pytest -v
python -m ruff check .
```
Without TEST_DATABASE_URL, the nine SQLite cases run and the four PostgreSQL cases are skipped. CI runs all 13 cases.

## API examples (server must be running)
```bash
curl -i http://127.0.0.1:8000/health
curl -i http://127.0.0.1:8000/tasks
curl -i -X POST http://127.0.0.1:8000/tasks -H 'Content-Type: application/json' -d '{"title":"Review PR"}'
curl -i -X PATCH http://127.0.0.1:8000/tasks/1 -H 'Content-Type: application/json' -d '{"status":"done"}'
curl -i -X DELETE http://127.0.0.1:8000/tasks/1
```
`PATCH` and `DELETE` on id 1 work only if id 1 exists. Check IDs via GET /tasks.

## PostgreSQL option
You must run a PostgreSQL service before using the PostgreSQL URL.
Set `DATABASE_URL` in Ubuntu shell before starting app:
```bash
export DATABASE_URL='postgresql+psycopg://taskuser:YOUR_PASSWORD@localhost:5432/taskdb'
python -m uvicorn app.main:app --reload
```
Host `localhost` is suitable when PostgreSQL is accessible at that address from the running process. **Inside an API Compose container, use the PostgreSQL service name** (e.g., `db`) as the host; `localhost` points back to the API container. Never commit credentials or `.env`.

## Docker
Build and run the API image alone (uses SQLite inside the container):
```bash
docker build -t task-api:local .
docker run --rm -p 8000:8000 task-api:local
curl -i http://127.0.0.1:8000/health
```
The image runs as a non-root user and has a `HEALTHCHECK` on `/health`.

## Docker Compose (API + PostgreSQL)
```bash
cp .env.example .env        # then change POSTGRES_PASSWORD
docker compose up -d --build --wait
docker compose ps           # db and api should be "healthy"
curl -i http://127.0.0.1:8000/tasks
```
- `db` (PostgreSQL 16) has a `pg_isready` healthcheck; `api` starts only after `db` is healthy.
- Inside Compose the API connects to host `db` (the service name), not `localhost`.
- Data lives in the named volume `pgdata` (`task-api_pgdata`), so it survives
  `docker compose down` + `up`. Only `docker compose down -v` deletes it.

Full end-to-end check (health, PostgreSQL row check, persistence after down/up):
```bash
CLEANUP=0 bash scripts/compose_smoke_test.sh
```
The smoke test defaults to a unique Compose project. Keep CLEANUP=0 to retain the volume, then run docker compose -p <printed-project> down to stop that isolated stack. If setting SMOKE_RUN_ID, choose an unused value. Export API_PORT before running the smoke test if the default port is busy.

`tests/test_postgres.py` runs every test in a temporary schema (`test_<random>`) and drops only
that schema, so tables in the target database are never dropped.

## PostgreSQL tests
`tests/test_postgres.py` runs only when `TEST_DATABASE_URL` is set (CI sets it with a PostgreSQL service):
```bash
TEST_DATABASE_URL='postgresql+psycopg://taskuser:PASSWORD@localhost:5432/taskdb' python -m pytest -v
```

## CI
`.github/workflows/ci.yml` runs on PRs and pushes to `main`:
1. `build-and-test`: Ruff + Pytest (SQLite and PostgreSQL service container).
2. `docker`: Docker build, run container and check `/health` + non-root, validate
   `compose.yaml`, then run `scripts/compose_smoke_test.sh`.

## Common problems
- `ModuleNotFoundError`: activate venv, install requirements, run from project root.
- DB file error: ensure `data/` exists and working directory is the repository root.
- Port busy: stop earlier server (`Ctrl+C`) or choose another port (`--port 8001`).
- PostgreSQL connection refused: DB server not running/URL/host/port incorrect; SQLite works without PostgreSQL.
- `404` on update/delete: ID does not exist; create a task first.

See the [API contract](docs/API_SPEC.md), [engineering decisions](docs/ENGINEERING_DECISIONS.md), [evidence index](evidence/MIDTERM_EVIDENCE.md), and [rubric audit](docs/RUBRIC_AUDIT.md).
