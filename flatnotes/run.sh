#!/bin/sh
set -e

CONFIG_PATH=/data/options.json

AUTH_TYPE=$(jq --raw-output '.FLATNOTES_AUTH_TYPE // "none"' "$CONFIG_PATH")

FLATNOTES_USERNAME=$(jq --raw-output '.FLATNOTES_USERNAME // ""' "$CONFIG_PATH")

FLATNOTES_PASSWORD=$(jq --raw-output '.FLATNOTES_PASSWORD // ""' "$CONFIG_PATH")
export FLATNOTES_PASSWORD

if [ "$AUTH_TYPE" = "homeassistant" ]; then
    HA_AUTH_USERNAME=$(jq --raw-output '.HA_AUTH_USERNAME // ""' "$CONFIG_PATH")
    if [ -z "$HA_AUTH_USERNAME" ]; then
        echo "HA_AUTH_USERNAME must be configured when FLATNOTES_AUTH_TYPE is homeassistant." >&2
        exit 1
    fi
    export HA_AUTH_USERNAME
    export HA_AUTH_ENABLED=true
    FLATNOTES_USERNAME=$HA_AUTH_USERNAME
    FLATNOTES_AUTH_TYPE=password
else
    export HA_AUTH_ENABLED=false
    FLATNOTES_AUTH_TYPE=$AUTH_TYPE
fi
export FLATNOTES_AUTH_TYPE
export FLATNOTES_USERNAME

FLATNOTES_SECRET_KEY=$(jq --raw-output '.FLATNOTES_SECRET_KEY // ""' "$CONFIG_PATH")
export FLATNOTES_SECRET_KEY

FLATNOTES_SESSION_EXPIRY_DAYS=$(jq --raw-output '.FLATNOTES_SESSION_EXPIRY_DAYS // 30' "$CONFIG_PATH")
export FLATNOTES_SESSION_EXPIRY_DAYS

FLATNOTES_TOTP_KEY=$(jq --raw-output '.FLATNOTES_TOTP_KEY // ""' "$CONFIG_PATH")
export FLATNOTES_TOTP_KEY

nginx -c /etc/nginx/nginx-ingress.conf

/entrypoint.sh
