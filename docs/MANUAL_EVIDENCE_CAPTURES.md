# Manual evidence captures

Use Windows Snipping Tool (Win+Shift+S). Save actual captures below evidence/screenshots. Keep the browser address, SHA or run number, and result visible as applicable. Do not display credentials or .env contents.

| File stem | Capture |
|---|---|
| E1_PR3_review_merge | [PR 3 conversation](https://github.com/hady1012/devops-midterm-task-api/pull/3). Capture ghadiabuawad's approval and merge events. |
| E1_PR6_review_merge | [PR 6 conversation](https://github.com/hady1012/devops-midterm-task-api/pull/6). Capture ghadiabuawad's approval and merge events. |
| E1_PR7_merge | [PR 7 conversation](https://github.com/hady1012/devops-midterm-task-api/pull/7). Capture the merger and commit as merge-only evidence. Capture reciprocal pre-merge review separately if it is obtained in a new PR. |
| E2_final_tests_ruff | Open PowerShell in the repository. Run Get-Content evidence/final-main-0247ca7-tests.txt. Capture the checkout path and SHA, pytest command and summary, and Ruff command and result. Caption as saved terminal output. |
| E3_F1_red | [F1 failed run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379700126). Open build-and-test, expand Pytest, and capture the done versus todo assertion and failing summary. |
| E3_F2_red | [F2 failed run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379699522). Open docker, expand Docker build, and capture the missing requirements.txt error. |
| E4_F1_green | [F1 successful run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379828901). Capture both successful jobs and corrective head 3e4ce64. |
| E4_F2_green | [F2 successful run](https://github.com/hady1012/devops-midterm-task-api/actions/runs/46379892786). Capture both successful jobs and corrective head a3c89f4. |
| E5_F3_runtime | Open Get-Content evidence/final-main-b117361-containers.txt in PowerShell. Capture the tracked image build, failed container exit and import error, and corrected HTTP 200. Caption as saved terminal output from b117361. |
| E6_F4_recovery | From the same b117361 output, capture the db-invalid resolution error and successful POST and GET after restoring db. Caption as saved terminal output. |
| E6_final_persistence | Open Get-Content evidence/final-main-0247ca7-compose.txt. Capture healthy api/db, the recorded task ID, the row count, the surviving named volume, and the same task after restart. Caption as saved terminal output. |

If the instructor requires a live terminal screenshot, capture the authorized final validation as it runs. The files above are genuine retained logs. A screenshot of a displayed log should be labeled accordingly.
