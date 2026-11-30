# Rubric audit

Scope: student guide for From Code to Green CI 2.0, supplied starter, and docs/API_SPEC.md. The separately referenced official specification was not supplied. Points are rubric weights.

| Rubric category | Weight | Status and evidence |
|---|---:|---|
| Collaboration | 12 | PARTIAL. Separate authors and reciprocal merges are recorded for PRs 1 and 2, but both lack a formal review. PR 3 has a genuine teammate approval and merge. The opposite direction remains unresolved. |
| Testing, lint and CI | 23 | VERIFIED. Seven API cases were added beyond the original two, plus four PostgreSQL cases. Fresh remote clone: 13 passing tests, Ruff and actionlint. Both CI jobs succeeded on b117361. Hosted F1/F2 red-to-green runs verified. |
| Docker and Compose | 20 | VERIFIED. Tracked image built and ran as UID 10001. Compose PostgreSQL, named-volume persistence and F3/F4 were verified against the clean remote clone. |
| Documentation and evidence | 10 | PARTIAL. README, seven engineering decisions, AI disclosure, and E1–E6 textual evidence are prepared. Authentic screenshots, staff access and reviewed documentation on main remain open. |
| Individual end-to-end explanation, engineering decisions, live debugging, individual responsibility and AI | 35 | NOT RUN. The oral defense is individual and instructor-assessed. The [study guide](INDIVIDUAL_DEFENSE_PREPARATION.md) covers the four areas weighted 10, 8, 12 and 5 points. |

## Requirement traceability

| Guide item | Status | Proof |
|---|---|---|
| M1 — Starter and repository | PASS | Original starter commit 32b6b61, two GitHub identities and verified original smoke baseline. |
| M2 — Reciprocal PR reviews and merges | PARTIAL | E1 records PRs 1–3. Confirm whether a new substantive teammate PR with a real pre-merge review can close the missing direction. A later PR leaves the historical gaps visible. |
| M3/M4 — API tests and lint | PASS | E2, 13 passed and Ruff passed from the remote clone. |
| M5 — CI | PASS | PR and main push triggers. Install, Ruff, pytest, Docker build and Compose in Actions. |
| M6 — F1/F2 | PASS | E3/E4 link separate failed and successful hosted runs for each experiment, plus commits and logs. |
| M7 — Docker and F3 | PASS | E5 shows build, runtime health, non-root port check and F3 recovery. |
| M8 — Compose, F4 and persistence | PASS | E6 shows PostgreSQL row durability, DNS failure, recovery and retained volume. |
| M9 — Reproducibility and release | PARTIAL | Baseline b117361 passed from a fresh remote clone. The documentation PR requires review and integration, screenshots and review disposition remain open, and the final tagged revision must be rechecked. |

See the [evidence index](../evidence/MIDTERM_EVIDENCE.md). No grade or release readiness is claimed.

## Final main audit update

Both CI jobs and local clean-clone tests and Compose persistence passed on 0247ca7. PR 6 was formally reviewed and merged in the same direction as PR 3. PR 7 was independently merged in the opposite direction, with no formal pre-merge review recorded. Collaboration remains partial. The screenshots, course-staff access, Moodle format and final tag remain blocked. See the final main verification section of the evidence index.

## Screenshot audit update

Authentic GitHub captures and captured views of saved terminal output now cover E1 through E6 where evidence exists. See the evidence index. PR 8 was formally approved and merged by ghadiabuawad. Reciprocal pre-merge review, staff access, Moodle instructions, reviewed integration of these captures and the final tag remain open.
