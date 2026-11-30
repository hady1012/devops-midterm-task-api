# Individual defense preparation

| Question | Answer to practice |
|---|---|
| Walk a change from branch to running API. | Open a PR from a feature branch. Review the actual head and confirm Ruff, pytest, image build, runtime health and Compose all pass. The other student reviews and merges. Verify main and rehearse from a fresh clone. |
| What did F1 and F2 prove? | F1 changed the default to done and the unchanged API contract tests failed. F2 ran pip before copying requirements.txt, so the Docker build failed. The correction in each draft PR produced green CI. |
| Can a successful image build still fail on startup? | Yes. Build instructions can succeed even when the Uvicorn target is wrong. In F3 the image built, the container exited with code 3 and logs showed an import error. The tracked image answered HTTP 200. |
| Why use db and service_healthy? | The API reaches PostgreSQL through Compose service DNS. Loopback refers to the API container itself. The database healthcheck gates startup. F4 demonstrated failure with an invalid hostname and recovery after restoring db. |
| How do you prove data persistence? | Create a task, save its ID, query the database, run down and up with the same project and volume, and verify that exact record. |
| How are tests separated from development data? | SQLite uses a temporary engine. PostgreSQL fixtures create a unique temporary schema, route connections through it, and clean up the schema they created. |
| What collaboration and AI evidence is available? | Explain your own contribution and where AI assisted. GitHub records the author and merger of each PR. PR 3 has a formal approval; PRs 1 and 2 do not. E1 records that gap. |

Practice each troubleshooting answer as hypothesis, command, observed evidence, correction and verification.
