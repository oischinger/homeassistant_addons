import json
import os
import secrets
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

from fastapi import HTTPException

from auth.local.local import LocalAuth
from auth.models import Login, Token
from helpers import get_env


class HomeAssistantAuth(LocalAuth):
    def __init__(self) -> None:
        self.username = get_env("HA_AUTH_USERNAME", mandatory=True).lower()
        self.secret_key = get_env("FLATNOTES_SECRET_KEY", mandatory=True)
        self.session_expiry_days = get_env(
            "FLATNOTES_SESSION_EXPIRY_DAYS", default=30, cast_int=True
        )

    def login(self, data: Login) -> Token:
        if not secrets.compare_digest(self.username, data.username.lower()):
            raise ValueError("Incorrect login credentials.")

        supervisor_token = os.environ.get("SUPERVISOR_TOKEN")
        if not supervisor_token:
            raise HTTPException(
                status_code=503,
                detail="Home Assistant authentication is unavailable.",
            )

        request = Request(
            "http://supervisor/auth",
            data=json.dumps(
                {"username": self.username, "password": data.password}
            ).encode("utf-8"),
            headers={
                "Authorization": f"Bearer {supervisor_token}",
                "Content-Type": "application/json",
            },
            method="POST",
        )
        try:
            with urlopen(request, timeout=10) as response:
                try:
                    result = json.loads(response.read())
                except json.JSONDecodeError as err:
                    raise HTTPException(
                        status_code=503,
                        detail="Home Assistant returned an invalid authentication response.",
                    ) from err
        except HTTPError as err:
            if err.code == 401:
                raise ValueError("Incorrect login credentials.") from err
            raise HTTPException(
                status_code=503,
                detail="Home Assistant authentication is unavailable.",
            ) from err
        except (URLError, TimeoutError) as err:
            raise HTTPException(
                status_code=503,
                detail="Home Assistant authentication is unavailable.",
            ) from err

        if (
            not isinstance(result, dict)
            or result.get("result") != "ok"
            or not isinstance(result.get("data"), dict)
            or not isinstance(result["data"].get("group_ids"), list)
        ):
            raise HTTPException(
                status_code=503,
                detail="Home Assistant returned an invalid authentication response.",
            )

        access_token = self._create_access_token(data={"sub": self.username})
        return Token(access_token=access_token)
