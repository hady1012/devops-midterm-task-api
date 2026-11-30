# Midterm evidence

Verification date: 2026-11-30 (Asia/Jerusalem). Codex ran the checks listed below under the authorized repository account and on a fresh local clone. The PR records identify the actual student accounts. The validated remote main was b1173615794cc3ebdfe3b6fc55e6e8aae7c4c07e.

## E1 — Collaboration (partial)

| PR | Author | Formal review | Merged by / commit | Successful CI |
|---|---|---|---|---|
| [1](https://github.com/hady1012/devops-midterm-task-api/pull/1) | hady1012 | None recorded | ghadiabuawad / d536737 | [PR](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46286447230), [main](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46288073398) |
| [2](https://github.com/hady1012/devops-midterm-task-api/pull/2) | ghadiabuawad | None recorded | hady1012 / 354c721 | [PR](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46377934269), [main](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46378594725) |
| [3](https://github.com/hady1012/devops-midterm-task-api/pull/3) | hady1012 | [Approved by ghadiabuawad](https://github.com/hady1012/devops-midterm-task-api/pull/3#pullrequestreview-6108736670) on 9bf62bf before merge | ghadiabuawad / b117361 | [PR](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46378916761), [main](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379946282) |

PR 3 provides formal review evidence for its own changes. Formal review by hady1012 on a teammate-authored PR is still missing. Confirm with course staff how to satisfy the requirement.

## E2 — Test and lint evidence (PASS)

Fresh private-remote clone of main at b117361. Installed requirements-dev.txt into a new virtual environment. Ran python -m pytest -v against a disposable PostgreSQL 16 container, python -m ruff check ., and actionlint. Result: 13 passed, one Starlette test-client deprecation warning, zero lint findings, actionlint exit 0. See [test output](final-main-b117361-tests.txt) and the [main CI run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379946282).

## E3 and E4 — Hosted red-to-green experiments (PASS)

The experiments started from then-current main 354c721. The corrected branch trees match that base. Both PRs remain drafts.

| Experiment | PR | Regression and E3 | Cause and observation | Corrective commit and E4 |
|---|---|---|---|---|
| F1 | [Draft 5](https://github.com/hady1012/devops-midterm-task-api/pull/5) | 16c015c, [failed run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379700126) | New tasks used done instead of todo. Three unchanged assertions failed and eight tests passed. | 3e4ce64 restored todo, [passing run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379828901) with 11 tests and both jobs passed. |
| F2 | [Draft 4](https://github.com/hady1012/devops-midterm-task-api/pull/4) | 7df11dc, [failed run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379699522) | pip ran before the requirements copy. The test job passed and Docker failed with Errno 2 for requirements.txt. | a3c89f4 restored COPY before RUN, [passing run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379892786) with 11 tests and both jobs passed. |

The adjacent github-f1 and github-f2 files contain direct GitHub Actions metadata and log excerpts.

## E5 — Image runtime and F3 (PASS)

From the clean b117361 checkout, docker build -t task-api-final-review:43e6dba9c4 . used the tracked Dockerfile. An isolated F3 variant built with app.missing:app and exited with code 3. docker logs showed the Uvicorn import error. The tracked image returned HTTP 200 and ran under UID 10001 after restoring the correct runtime target. See [container output](final-main-b117361-containers.txt).

## E6 — PostgreSQL, durability, and F4 (PASS)

On the same checkout, docker compose config --quiet passed. An external image-tag override referenced the image built from the tracked Dockerfile and avoided replacing an existing local image tag. The db and API were healthy in an isolated project. POST and GET returned task 1. After down and up without volume removal, GET returned the same ID, title, and status, and psql found exactly one matching row. The named volume was preserved.

An external override then changed the API database hostname to db-invalid. Compose logs showed a psycopg DNS resolution error. Removing the override restored db. POST created task 2 and GET returned both tasks. The final clone remained clean; the Compose and PostgreSQL test volumes were retained. See [container output](final-main-b117361-containers.txt).

## Submission gates

Authentic GitHub screenshots remain pending because the browser helper failed to start. Add captures of PR 3 review and merge, both red/green pairs, and the test/runtime results where required. Confirm course staff access to the private repository and resolve the E1 review gap. Create midterm-v2 only after required evidence, review, and green CI on the actual release main.
