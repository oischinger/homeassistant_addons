import os

if os.environ.get("HA_AUTH_ENABLED") == "true":
    from auth.homeassistant import HomeAssistantAuth as LocalAuth
else:
    from .local import LocalAuth
