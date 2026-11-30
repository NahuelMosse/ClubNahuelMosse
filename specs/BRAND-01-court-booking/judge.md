# Plan judge · BRAND-01

- ACT-01 · M · T2 leaves out three production files that its own planned tests need changed (`apps/api/app/main.py` title and description, `apps/api/app/modules/password_recovery/routes.py` page, `apps/api/pyproject.toml` description); `openapi.json` is generated from `create_app()` and compared byte for byte by pytest · card.md · plan · closed · T2 names them
- ACT-02 · M · the plan does not declare the existing CI tests that still check the old brand: pytest `test_non_functional_requirements.py` (same tag as the test REPO-01 replaced), `test_brevo_email_english.py`, `test_emails_with_design.py`, `test_readme_logo_and_screenshots.py`; flutter `bySemanticsLabel('Club Nahuel Mosse')` in 6 files and `'CLUBNAHUELMOSSE · …'` in 4 files · card.md · plan · closed · T6 and the `replaces:` lines of the Log

## Verified

- interpretation: meets
- contract: fails (ACT-01, ACT-02), both closed
- security: meets
- overdesign: meets
