# Midterm evidence

Verification date: 2026-11-30 (Asia/Jerusalem). Codex ran the checks listed below under the authorized repository account and on a fresh local clone. The PR records identify the actual student accounts. The validated remote main was b1173615794cc3ebdfe3b6fc55e6e8aae7c4c07e.

## E1 — Collaboration (partial)

| PR | Author | Formal review | Merged (UTC) / by / commit | Successful CI |
|---|---|---|---|---|
| [1](https://github.com/hady1012/devops-midterm-task-api/pull/1) | hady1012 | None recorded | 2026-11-29 17:10:07 / ghadiabuawad / d536737 | [PR](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46286447230), [main](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46288073398) |
| [2](https://github.com/hady1012/devops-midterm-task-api/pull/2) | ghadiabuawad | None recorded | 2026-11-30 08:04:20 / hady1012 / 354c721 | [PR](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46377934269), [main](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46378594725) |
| [3](https://github.com/hady1012/devops-midterm-task-api/pull/3) | hady1012 | [Approved by ghadiabuawad](https://github.com/hady1012/devops-midterm-task-api/pull/3#pullrequestreview-6108736670) on 9bf62bf before merge | 2026-11-30 08:14:11 / ghadiabuawad / b117361 | [PR](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46378916761), [main](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379946282) |

Review for PR 3: 2026-11-30 08:14:02 UTC. The E1 verification was a read-only GitHub audit. No corrective action was taken on the already merged PRs.

PR 3 provides formal review evidence for its own changes. Formal review by hady1012 on a teammate-authored PR is still missing. Confirm with course staff how to satisfy the requirement.

## E2 — Test and lint evidence (PASS)

Date: 2026-11-30. Responsible student account: hady1012. Operator: Codex. No failure or correction in this check.

Fresh private-remote clone of main at b117361. Installed requirements-dev.txt into a new virtual environment. Ran python -m pytest -v against a disposable PostgreSQL 16 container, python -m ruff check ., and actionlint. Result: 13 passed, one Starlette test-client deprecation warning, zero lint findings, actionlint exit 0. See [test output](final-main-b117361-tests.txt) and the [main CI run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379946282).

## E3 and E4 — Hosted red-to-green experiments (PASS)

Date: 2026-11-30. Responsible student account: hady1012. Operator: Codex. Each row identifies the actual failing step and the run that verified the correction.

The experiments started from then-current main 354c721. The corrected branch trees match that base. Both PRs remain drafts.

| Experiment | PR | Regression and E3 | Cause and observation | Corrective commit and E4 |
|---|---|---|---|---|
| F1 | [Draft 5](https://github.com/hady1012/devops-midterm-task-api/pull/5) | 16c015c, [failed run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379700126) | New tasks used done instead of todo. Three unchanged assertions failed and eight tests passed. | 3e4ce64 restored todo, [passing run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379828901) with 11 tests and both jobs passed. |
| F2 | [Draft 4](https://github.com/hady1012/devops-midterm-task-api/pull/4) | 7df11dc, [failed run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379699522) | pip ran before the requirements copy. The test job passed and Docker failed with Errno 2 for requirements.txt. | a3c89f4 restored COPY before RUN, [passing run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379892786) with 11 tests and both jobs passed. |

The adjacent github-f1 and github-f2 files contain direct GitHub Actions metadata and log excerpts.

## E5 — Image runtime and F3 (PASS)

Date: 2026-11-30. Responsible student account: hady1012. Operator: Codex.

From the clean b117361 checkout, docker build -t task-api-final-review:43e6dba9c4 . used the tracked Dockerfile. An isolated F3 variant built with app.missing:app and exited with code 3. docker logs showed the Uvicorn import error. The tracked image used the correct app.main:app target. It was started with docker run on an allocated loopback port. GET /health returned HTTP 200 and docker exec id -u reported UID 10001. See [container output](final-main-b117361-containers.txt).

## E6 — PostgreSQL, durability, and F4 (PASS)

Date: 2026-11-30. Responsible student account: hady1012. Operator: Codex.

On the same checkout, docker compose config --quiet passed. An external image-tag override referenced the image built from the tracked Dockerfile and avoided replacing an existing local image tag. The db and API were healthy in an isolated project. POST and GET returned task 1. After down and up without volume removal, GET returned the same ID, title, and status, and psql found exactly one matching row. The named volume was preserved.

An external override then changed the API database hostname to db-invalid. docker compose logs api showed a psycopg DNS resolution error. Removing the override restored db. POST created task 2 and GET returned both tasks. The final clone remained clean; the Compose and PostgreSQL test volumes were retained. See [container output](final-main-b117361-containers.txt).

## Submission gates

Authentic GitHub captures are indexed below, including the hosted red/green pairs and saved terminal output. Confirm course staff access to the private repository and resolve the E1 review gap. Create midterm-v2 only after required evidence, review, and green CI on the actual release main.

## Screenshot capture checklist

| Evidence | What to capture |
|---|---|
| E1 | PR 3 approval and merged-by events, and the corresponding pre-merge review and merge for any corrective teammate PR. PRs 1 and 2 can support merger evidence only. |
| E2 | Terminal with the checkout path, pytest and Ruff commands and their observed summaries. |
| E3 | The actual failing Pytest and Docker Build steps of the linked F1 and F2 runs. |
| E4 | The successful jobs on each linked corrective commit. |
| E5 | Terminal image build, F3 container exit/log, and corrected HTTP 200. |
| E6 | Terminal Compose service health, F4 log and recovery, and identical task ID before and after restart. |

Only the two student accounts were listed as collaborators on audit, and no invitations were pending. A staff GitHub account approved by the course is needed before verification of staff access. The checked student guide mentions Moodle for submission timing and requires repository access. The separate Moodle submission format remains unverified.

## Final main verification and later merges

Date: 2026-11-30 (Asia/Jerusalem). Responsible student account: hady1012. Operator: Codex. GitHub main: 0247ca7aa7b971b2a00ea02f237993b630129090. The [push CI run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46386936550) succeeded in both jobs.

- E1 — [PR 6 approval](https://github.com/hady1012/devops-midterm-task-api/pull/6#pullrequestreview-6109184618) was submitted by ghadiabuawad at 08:52:41 UTC, followed by their merge at 08:52:43 UTC in f2240b0. [PR 7](https://github.com/hady1012/devops-midterm-task-api/pull/7) was authored by ghadiabuawad and merged by hady1012 at 09:02:59 UTC in 0247ca7. The GitHub PR API returned zero formal reviews, zero inline comments and zero conversation comments for PR 7. The user's review notes in chat are not a formal pre-merge GitHub review. E1 remains incomplete. PRs 1 and 2 retain their historical review gaps.
- E2 — [Fresh-clone log](final-main-0247ca7-tests.txt): 13 tests passed with PostgreSQL 16, Ruff and actionlint passed, and the Windows-style checkout used LF. The pytest run retained one Starlette deprecation warning.
- E3/E4 — Hosted red and green chains remain verified above. No experiment history changed.
- E5/E6 — [Final clean-clone Compose log](final-main-0247ca7-compose.txt): tracked Dockerfile built, Compose configuration validated, both services became healthy, PostgreSQL contained the created row, and the API returned the same task after down/up. An external override changed only the image tag to isolate the validation. CLEANUP=0 preserved the test volume. The final stop used down without volume removal. The log contains the script's printed example removal command, which was not executed. F3 and F4 retain their original b117361 evidence. The tracked application, tests, Dockerfile, Compose and smoke script contents match that baseline.
- Screenshots — [Exact manual captures](../docs/MANUAL_EVIDENCE_CAPTURES.md). The captures are indexed below.
- Acceptance gates — Confirm course staff's approved GitHub account and access to the private repo, and obtain the actual Moodle assignment instructions (submission type and contents). Resolve E1 with the instructor, integrate reviewed documentation before creating or pushing midterm-v2.


## Authentic screenshot index

Captured on 2026-11-30 from the signed-in GitHub in-app browser. E2, E5 and E6 are screenshots of the original terminal logs rendered on GitHub. The underlying runs and checkout SHAs remain identified in the logs.

| Evidence | Captures |
|---|---|
| E1 | [PR 3 approval and merge](screenshots/E1_PR3_review_merge.jpg), [PR 6 approval and merge](screenshots/E1_PR6_review_merge.jpg), [PR 7 merge only](screenshots/E1_PR7_merge.jpg), [PR 8 approval and merge](screenshots/E1_PR8_review_merge.jpg). GitHub shows no formal pre-merge review for PR 7. |
| E2 | [Pytest and Ruff saved terminal output](screenshots/E2_final_tests_ruff.jpg). |
| E3 | [F1 failed job](screenshots/E3_F1_red.jpg), [F1 assertion and summary](screenshots/E3_F1_error_detail.jpg), [F2 failed job](screenshots/E3_F2_red.jpg), [F2 missing requirements.txt](screenshots/E3_F2_error_detail.jpg). |
| E4 | [F1 passing correction](screenshots/E4_F1_green.jpg), [F2 passing correction](screenshots/E4_F2_green.jpg). |
| E5 | [Docker build, F3 failure and HTTP 200 recovery](screenshots/E5_F3_runtime.jpg). |
| E6 | [F4 connection failure and recovery](screenshots/E6_F4_recovery.jpg), [Compose health and retained task](screenshots/E6_final_persistence.jpg). |
| Main CI | [Both jobs green on 195f9e9](screenshots/FINAL_main_195f9e9_ci.jpg). |

[PR 8 approval](https://github.com/hady1012/devops-midterm-task-api/pull/8#pullrequestreview-6118818577) and merge provide the same direction of formal review as PRs 3 and 6. The reciprocal E1 gap, staff access and final release tag remain open.
