#!/bin/sh
set -e

nginx -c /etc/nginx/nginx-ingress.conf
exec "$@"
