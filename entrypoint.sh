#!/bin/sh
set -e

export PORT="${PORT:-8080}"
export ATOMIC_INTERNAL_PORT="${ATOMIC_INTERNAL_PORT:-8081}"
export ATOMIC_DATA_DIR="${ATOMIC_DATA_DIR:-/data}"

mkdir -p "$ATOMIC_DATA_DIR"
chown -R atomic:atomic "$ATOMIC_DATA_DIR"

envsubst '${PORT} ${ATOMIC_INTERNAL_PORT}' \
    < /etc/nginx/templates/default.conf.template \
    > /etc/nginx/conf.d/default.conf

exec supervisord -c /etc/supervisor/conf.d/supervisord.conf
