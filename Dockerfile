FROM alpine:latest AS builder
RUN apk add -U --no-cache go git
RUN git clone --recursive https://github.com/kzemek/go-mmproxy.git /opt/src
WORKDIR /opt/src
RUN go build -o go-mmproxy -v

FROM alpine:latest AS runner
COPY --chmod=755 --from=ochinchina/supervisord:latest /usr/local/bin/supervisord /usr/local/bin/supervisord
COPY --chmod=755 --from=builder /opt/src/go-mmproxy /usr/local/bin/go-mmproxy
COPY supervisord.conf /etc/supervisord.conf
COPY generate.rb /usr/local/bin/generate.rb
COPY --chmod=755 setup-routing.sh /usr/local/bin/setup-routing.sh
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh
RUN apk add -U --no-cache mruby

# Thanks, Windows...
RUN sed -i 's/\r$//' \
    /usr/local/bin/entrypoint.sh \
    /usr/local/bin/setup-routing.sh \
    /usr/local/bin/generate.rb

CMD ["/usr/local/bin/entrypoint.sh"]
