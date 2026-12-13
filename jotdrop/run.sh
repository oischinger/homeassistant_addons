#!/bin/sh
set -eu

MEDIA_SUBDIR="$(node -e 'const options = JSON.parse(require("node:fs").readFileSync("/data/options.json", "utf8")); process.stdout.write(options.MEDIA_SUBDIR || "jotdrop")')"
case "$MEDIA_SUBDIR" in
    ""|.|..|*[!A-Za-z0-9._-]*)
        echo "MEDIA_SUBDIR must be a single directory name using only letters, numbers, dots, underscores, or hyphens." >&2
        exit 1
        ;;
esac

MEDIA_DATA_DIR="/media/$MEDIA_SUBDIR"
mkdir -p "$MEDIA_DATA_DIR"
export JOTDROP_CLOUD_DATA_DIR="$MEDIA_DATA_DIR"

if [ ! -e "$MEDIA_DATA_DIR/cloud.db" ] && [ -f /data/cloud.db ]; then
    migration_dir="$MEDIA_DATA_DIR/.jotdrop-migration"
    mkdir -p "$migration_dir"
    cp -p /data/cloud.db "$migration_dir/cloud.db"
    if [ -f /data/cloud.db-wal ]; then
        cp -p /data/cloud.db-wal "$migration_dir/cloud.db-wal"
        mv -f "$migration_dir/cloud.db-wal" "$MEDIA_DATA_DIR/cloud.db-wal"
    fi
    mv -f "$migration_dir/cloud.db" "$MEDIA_DATA_DIR/cloud.db"
    rmdir "$migration_dir"
fi

if [ ! -e "$MEDIA_DATA_DIR/server.key" ] && [ -f /data/server.key ]; then
    cp -p /data/server.key "$MEDIA_DATA_DIR/server.key"
fi

if [ ! -s "$MEDIA_DATA_DIR/server.key" ]; then
    umask 077
    node -e "process.stdout.write(require('node:crypto').randomBytes(32).toString('base64url'))" > "$MEDIA_DATA_DIR/server.key"
fi

chmod 600 "$MEDIA_DATA_DIR/server.key"
export JOTDROP_CLOUD_SERVER_KEY="$(cat "$MEDIA_DATA_DIR/server.key")"

node /configure-nginx.js
nginx -c /etc/nginx/nginx-ingress.conf
exec "$@"
