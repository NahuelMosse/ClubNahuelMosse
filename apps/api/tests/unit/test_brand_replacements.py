"""The tests that named the old brand, replaced to name Court Booking (BRAND-01)."""

# ruff: noqa: E501  (test titles carry their tags and are not split)
import json
from pathlib import Path
from typing import Any, cast
from uuid import UUID

import pytest

from app.modules.password_recovery.rules import Message as RecoveryMessage
from app.modules.password_recovery.rules import Recipient
from app.modules.password_recovery.use_cases import request_link
from app.shared import email
from app.shared.config import config
from app.shared.message import Message

ROOT = Path(__file__).resolve().parents[4]
README = (ROOT / "README.md").read_text(encoding="utf-8")
LOGO = "docs/logo.png"
APP_ICON = ROOT / "apps" / "mobile" / "assets" / "icono" / "icono.png"
BASE_LINK = "https://club.example"
ADDRESS = "ana@example.com"
MESSAGE = Message(recipient="lucia+club@example.com", subject="Create a new password", body="Hola")


class _Response:
    def __enter__(self) -> "_Response":
        return self

    def __exit__(self, *_: object) -> None:
        return None


class _Links:
    def recipient(self, email: str) -> Recipient:
        return Recipient(UUID(int=1), "Ana", ADDRESS)

    def issue(
        self, user_id: UUID, code_hash: str, validity_minutes: int, max_per_hour: int
    ) -> bool:
        return True


def _recovery() -> RecoveryMessage:
    message = request_link(ADDRESS, BASE_LINK, cast(Any, _Links()))
    assert message is not None
    return message


def test_in_brevo_mode_the_email_goes_out_through_the_api_with_key_sender_and_text(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """with «EMAIL_MODE=brevo» the email goes out through the Brevo API with its key, sender, recipient, subject and body @MAIL-01-S1 @assumption:MAIL-01-ASM-02 @BRAND-01-S2"""
    monkeypatch.setattr(config, "email_mode", "brevo")
    monkeypatch.setattr(config, "brevo_api_key", "clave-secreta")
    monkeypatch.setattr(config, "email_sender", "club@example.com")
    requests: list[Any] = []

    def fake_urlopen(request: Any, timeout: float | None = None) -> _Response:
        requests.append((request, timeout))
        return _Response()

    monkeypatch.setattr("urllib.request.urlopen", fake_urlopen)
    monkeypatch.setattr(
        "smtplib.SMTP", lambda *a, **k: pytest.fail("must not open an SMTP connection")
    )
    email.send(MESSAGE)

    ((request, timeout),) = requests
    assert request.full_url == "https://api.brevo.com/v3/smtp/email"
    assert request.get_method() == "POST"
    assert request.get_header("Api-key") == "clave-secreta"
    assert request.get_header("Content-type") == "application/json"
    assert timeout == 10
    assert json.loads(request.data) == {
        "sender": {"email": "club@example.com", "name": "Court Booking"},
        "to": [{"email": "lucia+club@example.com"}],
        "subject": "Create a new password",
        "textContent": "Hola",
    }


def test_the_recovery_email_goes_out_in_html_with_the_template_the_greeting_the_link_button_and_the_expiry() -> (
    None
):
    """the recovery email goes out in HTML with the template, the greeting, the link button and the expiry
    @MAIL-02-S1 @assumption:MAIL-02-ASM-03 @BRAND-01-S2"""
    html = _recovery().html

    assert html is not None
    for mark in ("#0A0A0B", "#141416", "#D4FF3D", "#A1A1AA", "COURT BOOKING", "<table"):
        assert mark in html
    assert "CLUB NAHUEL MOSSE" not in html
    assert "<script" not in html
    assert "<img" not in html
    assert "Hi Ana" in html
    assert "Create new password" in html
    assert f'href="{BASE_LINK}/link/recover#code=' in html
    assert "30 minutes" in html
    assert "only once" in html
    assert "ignore this email" in html


def test_the_readme_opens_with_the_app_logo_above_the_name() -> None:
    """the README opens with the app logo above the name
    @DOC-09-S1 @assumption:DOC-09-ASM-02 @BRAND-01-S2"""
    assert README.index(LOGO) < README.index("Court Booking</h1>")
    assert (ROOT / LOGO).read_bytes() == APP_ICON.read_bytes()
