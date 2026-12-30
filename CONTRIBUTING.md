# Contributing to LIBRIX

1. Create a feature branch from `main`.
2. Keep SQL changes in the numbered `database/` scripts and update the documentation.
3. Use parameterized SQL for all user-controlled values.
4. Add or update tests for business rules.
5. Run `pytest -q` before opening a pull request.
6. Never commit `.env`, credentials, real student records or database dumps containing personal data.

Use descriptive commits, for example: `feat: add reservation queue workflow`.
