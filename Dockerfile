# syntax=docker/dockerfile:1
FROM --platform=$BUILDPLATFORM node:22-alpine AS web-builder
WORKDIR /src/web
COPY web/package.json web/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY web/ ./
RUN mkdir -p /src/internal/server/dist && npm run build

FROM --platform=$BUILDPLATFORM golang:1.26-alpine AS go-builder
ARG VERSION=v1.3.14
ARG TARGETOS
ARG TARGETARCH
ENV CGO_ENABLED=0 \
    GOTOOLCHAIN=auto
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download || (sleep 3 && go mod download)
COPY cmd/ ./cmd/
COPY internal/ ./internal/
COPY --from=web-builder /src/internal/server/dist ./internal/server/dist
RUN BUILD_OS="${TARGETOS:-linux}" && \
    BUILD_ARCH="${TARGETARCH:-$(go env GOARCH)}" && \
    GOOS="$BUILD_OS" GOARCH="$BUILD_ARCH" go build -trimpath -ldflags="-s -w -X main.version=${VERSION}" -o /out/maillite-onlyin ./cmd/mailbox-hub && \
    if grep -aEq "(translate\.google|api\.telegram\.org|api\.day\.app|net/smtp)" /out/maillite-onlyin; then \
      echo "ERROR: unexpected outbound module symbol in maillite-onlyin binary" >&2; exit 1; \
    fi

FROM alpine:3.21
LABEL org.opencontainers.image.title="MailLite OnlyIn" \
      org.opencontainers.image.description="Read-only multi-mailbox IMAP inbox & local OTP hub (Zero SMTP/push/translation outbound code)" \
      org.opencontainers.image.source="https://github.com/jzPPP3333/maillite-onlyin" \
      org.opencontainers.image.licenses="MIT"
RUN apk add --no-cache ca-certificates tzdata su-exec && \
    addgroup -S mailbox && adduser -S -G mailbox mailbox && \
    mkdir -p /data && chown -R mailbox:mailbox /data
COPY --from=go-builder /out/maillite-onlyin /usr/local/bin/maillite-onlyin
COPY scripts/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh && \
    ln -s /usr/local/bin/maillite-onlyin /usr/local/bin/mailbox-hub
VOLUME ["/data"]
EXPOSE 18888
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:18888/api/health >/dev/null || exit 1
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["maillite-onlyin", "serve", "--host", "0.0.0.0", "--port", "18888", "--data-dir", "/data", "--require-auth"]
