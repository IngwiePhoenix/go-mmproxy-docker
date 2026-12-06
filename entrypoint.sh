#!/bin/sh
set -eux

# Generate the config
mruby /usr/local/bin/generate.rb "${PORT_MAPPINGS:?PORT_MAPPINGS is required}"

# Prepare the routing
/usr/local/bin/setup-routing.sh

# Actually run supervisord
exec /usr/local/bin/supervisord -c /run/supervisord.conf
