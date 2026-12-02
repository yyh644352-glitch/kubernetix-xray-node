FROM alpine:3.20

# Xray + Caddy. Caddy fronts $PORT (default 3000; the platform may inject its own $PORT):
# / returns 200 for the platform health check (Xray alone answers 400 to a
# plain GET, which would fail the probe), /ws-<path> is reverse-proxied to
# Xray. The gateway terminates TLS, so Xray runs plain WS inside.
RUN apk add --no-cache ca-certificates caddy curl unzip && \
    ln -sf "$(command -v caddy)" /usr/local/bin/caddy && \
    ARCH=$(uname -m) && \
    case "$ARCH" in \
      x86_64) XARCH=64 ;; \
      aarch64) XARCH=arm64-v8a ;; \
      *) echo "unsupported arch: $ARCH" && exit 1 ;; \
    esac && \
    curl -L -o /tmp/xray.zip "https://github.com/XTLS/Xray-core/releases/download/v25.10.15/Xray-linux-${XARCH}.zip" && \
    unzip /tmp/xray.zip -d /usr/local/bin/ && \
    chmod +x /usr/local/bin/xray && \
    rm /tmp/xray.zip

ENV PORT=3000
COPY config.json /usr/local/etc/xray/config.json
COPY Caddyfile /etc/caddy/Caddyfile
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 3000
ENTRYPOINT ["/entrypoint.sh"]
