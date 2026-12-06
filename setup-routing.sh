#!/bin/sh
set -eu

TABLE=123
PRIORITY=10000

echo "Configuring IPv4 transparent proxy routing..."

ip -4 route replace local 0.0.0.0/0 dev lo table "$TABLE"

if ! ip -4 rule show | grep -Fq \
    "$PRIORITY: from 127.0.0.0/8 iif lo lookup $TABLE"; then

    ip -4 rule add priority "$PRIORITY" \
        from 127.0.0.0/8 \
        iif lo \
        table "$TABLE"
fi

if [ "${MM_ENABLE_IPV6:-true}" = "true" ]; then
    echo "Configuring IPv6 transparent proxy routing..."

    if ip -6 route replace local ::/0 dev lo table "$TABLE" 2>/dev/null; then
        if ! ip -6 rule show | grep -Fq \
            "$PRIORITY: from ::1/128 iif lo lookup $TABLE"; then

            ip -6 rule add priority "$PRIORITY" \
                from ::1/128 \
                iif lo \
                table "$TABLE"
        fi
    else
        echo "IPv6 routing unavailable; skipping."
    fi
fi

echo "Routing configuration complete."
