ARG ALPINE_IMAGE=alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
# Upstream rofl0r/microsocks commit to build; Renovate bumps it (renovate.json).
ARG MICROSOCKS_SHA=add78bb65b3bd10c4cd48dc4933b2b12cfb1616c

FROM ${ALPINE_IMAGE} AS build
ARG MICROSOCKS_SHA
RUN apk add --no-cache build-base curl file
RUN test -n "${MICROSOCKS_SHA}" \
 && curl -fL "https://github.com/rofl0r/microsocks/archive/${MICROSOCKS_SHA}.tar.gz" | tar xz -C /tmp \
 && cd "/tmp/microsocks-${MICROSOCKS_SHA}" \
 && make CFLAGS="-static -Wall -std=c99" LDFLAGS="-static" \
 && strip microsocks \
 && file microsocks \
 && file microsocks | grep -q static \
 && cp microsocks /microsocks

FROM scratch
ARG MICROSOCKS_SHA
LABEL org.opencontainers.image.title="microsocks" \
      org.opencontainers.image.description="Static arm64 build of rofl0r/microsocks for RouterOS containers" \
      org.opencontainers.image.revision="${MICROSOCKS_SHA}" \
      org.opencontainers.image.source="https://github.com/rofl0r/microsocks"
COPY --from=build /microsocks /microsocks
ENTRYPOINT ["/microsocks", "-p", "1080"]
