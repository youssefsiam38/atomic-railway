# syntax=docker/dockerfile:1
#
# All-in-one Atomic image: atomic-server + bundled frontend + nginx in one
# container. Reuses the upstream prebuilt binaries from GHCR so this image
# builds in seconds and never needs the atomic source tree.
#
# Listens on a single port (defaults to 8080, honors $PORT) and persists state
# to a single mount: /data.

FROM ghcr.io/kenforthewin/atomic-server:latest AS server-src
FROM ghcr.io/kenforthewin/atomic-web:latest AS web-src

FROM nginx:1.28-bookworm

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates curl gettext-base supervisor && \
    rm -rf /var/lib/apt/lists/*

RUN useradd --system --create-home --shell /bin/false atomic && \
    mkdir -p /data && chown atomic:atomic /data

COPY --from=server-src /usr/local/bin/atomic-server /usr/local/bin/atomic-server
COPY --from=web-src    /usr/share/nginx/html        /usr/share/nginx/html

RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx.conf.template      /etc/nginx/templates/default.conf.template
COPY supervisord.conf         /etc/supervisor/conf.d/supervisord.conf
COPY entrypoint.sh            /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Opinionated defaults — operator does not need to touch these.
ENV ATOMIC_STORAGE=sqlite \
    ATOMIC_DATA_DIR=/data \
    ATOMIC_INTERNAL_PORT=8081 \
    PORT=8080

VOLUME /data
EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=5s --start-period=20s --retries=3 \
    CMD curl -fsS "http://127.0.0.1:${PORT}/health" || exit 1

ENTRYPOINT ["/entrypoint.sh"]
