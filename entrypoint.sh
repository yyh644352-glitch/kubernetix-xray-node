#!/bin/sh
set -e
export PORT=${PORT:-3000}
# Xray on a fixed internal port; Caddy (foreground) fronts $PORT.
# $PORT defaults to 3000 (Dockerfile ENV); the platform may override it.
/usr/local/bin/xray -config /usr/local/etc/xray/config.json &
sleep 2
kill -0 $! 2>/dev/null || { echo "xray failed to start"; exit 1; }
exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
