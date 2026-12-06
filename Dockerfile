# syntax=docker/dockerfile:1

# Cross-compile both Go programs on the BuildKit host. This avoids running the
# Go compiler under QEMU for arm64 and riscv64 targets.
FROM --platform=$BUILDPLATFORM alpine:3.25 AS builder

ARG TARGETOS
ARG TARGETARCH

RUN apk add --no-cache go git
RUN mkdir -p /out

RUN git clone --recursive https://github.com/kzemek/go-mmproxy.git /opt/go-mmproxy
WORKDIR /opt/go-mmproxy
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath -ldflags="-s -w" -o /out/go-mmproxy -v

# Build the Go supervisor from source instead of copying the old amd64-only
# Docker Hub image. v0.7.6 requires Go 1.27, provided by Alpine 3.25.
RUN git clone --depth 1 --branch v0.7.6 \
    https://github.com/ochinchina/supervisord.git /opt/supervisord
WORKDIR /opt/supervisord
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -a -tags release -trimpath -ldflags="-s -w" \
    -o /out/supervisord .

FROM alpine:3.25 AS runner

RUN apk add --no-cache iproute2 mruby

COPY --chmod=755 --from=builder /out/supervisord /usr/local/bin/supervisord
COPY --chmod=755 --from=builder /out/go-mmproxy /usr/local/bin/go-mmproxy
COPY supervisord.conf /etc/supervisord.conf
COPY generate.rb /usr/local/bin/generate.rb
COPY --chmod=755 setup-routing.sh /usr/local/bin/setup-routing.sh
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh

# Thanks, Windows...
RUN sed -i 's/\r$//' \
    /usr/local/bin/entrypoint.sh \
    /usr/local/bin/setup-routing.sh \
    /usr/local/bin/generate.rb

CMD ["/usr/local/bin/entrypoint.sh"]
