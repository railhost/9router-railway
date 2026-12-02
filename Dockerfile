# 9Router for Railway.
# Builds on the official 9Router image, pinned to a release. The update
# workflow (.github/workflows/update.yml) bumps NINEROUTER_VERSION after a
# smoke test.
#
# The additions: data on the Railway volume at /data, Railway's port, and
# docker-entrypoint.sh, which fixes volume ownership, refuses to start a fresh
# instance without a dashboard password, and runs 9Router as the image's
# unprivileged `node` user.
ARG NINEROUTER_VERSION=0.5.123
FROM decolua/9router:${NINEROUTER_VERSION}

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# DATA_DIR holds the SQLite database (db/data.sqlite), its backups, and the
# secrets 9Router generates on the first boot (jwt-secret, machine-id,
# auth/cli-secret).
# AUTH_COOKIE_SECURE marks login cookies HTTPS-only, as Railway serves HTTPS.
ENV PORT=8080 \
    HOSTNAME=0.0.0.0 \
    NODE_ENV=production \
    DATA_DIR=/data \
    AUTH_COOKIE_SECURE=true \
    NEXT_TELEMETRY_DISABLED=1

EXPOSE 8080
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["node", "custom-server.js"]
