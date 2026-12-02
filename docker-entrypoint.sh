#!/bin/sh
# Starts 9Router on $PORT with its data on the Railway volume, as the
# unprivileged `node` user.
#
# 9Router's dashboard password falls back to "123456" when INITIAL_PASSWORD is
# empty, so this script refuses to start a fresh instance without one.
set -eu

DATA_DIR="${DATA_DIR:-/data}"
APP_USER=node

log() { echo "[railway-entrypoint] $*"; }

# Railway mounts volumes as root. Fix ownership once, then drop privileges.
if [ "$(id -u)" = 0 ]; then
  mkdir -p "$DATA_DIR"
  rm -rf "$DATA_DIR/lost+found"
  if [ "$(stat -c %U "$DATA_DIR")" != "$APP_USER" ]; then
    log "Giving $APP_USER ownership of $DATA_DIR"
    chown -R "$APP_USER:$APP_USER" "$DATA_DIR"
  fi
  exec su-exec "$APP_USER" "$0" "$@"
fi

# SSO callbacks and dashboard links use the public URL.
if [ -z "${BASE_URL:-}" ] && [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
  export BASE_URL="https://$RAILWAY_PUBLIC_DOMAIN"
fi
if [ -z "${NEXT_PUBLIC_BASE_URL:-}" ] && [ -n "${BASE_URL:-}" ]; then
  export NEXT_PUBLIC_BASE_URL="$BASE_URL"
fi

if [ -z "${INITIAL_PASSWORD:-}" ] && [ ! -f "$DATA_DIR/db/data.sqlite" ]; then
  log "ERROR: INITIAL_PASSWORD is empty. Set it so the first boot locks the dashboard."
  exit 1
fi
if [ -z "${API_KEY_SECRET:-}" ]; then
  log "WARNING: API_KEY_SECRET is empty; 9Router signs API keys with its public default."
fi

log "Starting 9Router $(node -p 'require("/app/package.json").version' 2>/dev/null || echo '?') on port ${PORT:-8080}"
exec "$@"
