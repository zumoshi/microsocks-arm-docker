# syntax=docker/dockerfile:1.7

ARG ALPINE_VERSION=3.21
ARG MICROSOCKS_SHA

FROM alpine:${ALPINE_VERSION} AS build
RUN apk add --no-cache build-base curl file
RUN curl -fL https://github.com/rofl0r/microsocks/archive/refs/heads/master.tar.gz | tar xz -C /tmp \
 && cd /tmp/microsocks-master \
 && make CFLAGS="-static -Wall -std=c99" LDFLAGS="-static" \
 && strip microsocks \
 && file microsocks \
 && file microsocks | grep -q static

FROM scratch
ARG MICROSOCKS_SHA
LABEL org.opencontainers.image.title="microsocks" \
      org.opencontainers.image.description="Static arm64 build of rofl0r/microsocks for RouterOS containers" \
      org.opencontainers.image.revision="${MICROSOCKS_SHA}" \
      org.opencontainers.image.source="https://github.com/rofl0r/microsocks"
COPY --from=build /tmp/microsocks-master/microsocks /microsocks
ENTRYPOINT ["/microsocks", "-p", "1080"]
