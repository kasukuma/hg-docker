#!/bin/sh
set -eu

log() {
  printf '[%s] %s\n' "$(date -u +%FT%TZ)" "$*"
}

if ! command -v node >/dev/null 2>&1; then
  log 'ERROR: Node.js is not available in the container'
  exit 1
fi

HONEYGAIN_BIN='./honeygain'
if [ ! -x "$HONEYGAIN_BIN" ]; then
  if command -v honeygain >/dev/null 2>&1; then
    HONEYGAIN_BIN="$(command -v honeygain)"
  else
    log 'ERROR: honeygain binary was not found in the base image'
    exit 1
  fi
fi

# Allow pass-through for commands like -tou-get, -version, or -h
if [ "$#" -gt 0 ]; then
  exec "$HONEYGAIN_BIN" "$@"
fi

: "${HONEYGAIN_EMAIL:?HONEYGAIN_EMAIL is required}"
: "${HONEYGAIN_PASSWORD:?HONEYGAIN_PASSWORD is required}"
DEVICE_NAME="${HONEYGAIN_DEVICE:-${DEVICE_NAME:-}}"
: "${DEVICE_NAME:?HONEYGAIN_DEVICE (or DEVICE_NAME) is required}"

PORT="${PORT:-10000}"
log "Starting HTTP health endpoint on 0.0.0.0:${PORT}"
node /opt/peer/health.js &

# Never print HONEYGAIN_PASSWORD to logs.
log "Starting Honeygain CLI (device=${DEVICE_NAME})"
exec "$HONEYGAIN_BIN" \
  -tou-accept \
  -email "$HONEYGAIN_EMAIL" \
  -pass "$HONEYGAIN_PASSWORD" \
  -device "$DEVICE_NAME"
