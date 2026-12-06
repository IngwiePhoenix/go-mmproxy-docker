Just a small Docker container that runs `go-mmproxy`. I need that for my Kubernetes stuff - so I decided to throw this together real quick. It solves a very specific and nieche purpose: Preserve a client IP across a network, from ingress to destination. HAProxy's PROXY v2 protocol is made to solve this; and this little tool can unwrap the additional information and then pass it to the target application.

For me, it allows me to preserve the client IP all the way to Forgejo's SSH server.

Configuration happens purely in environment variables:

```
PORT_MAPPINGS: "tcp:2222:9000"
MM_VERBOSE: "2"
```

- `PORT_MAPPINGS`: Comma separated list of port mappings: `<tcp/udp>:<listen>:<target>`
- `MM_VERBOSE`: Control `go-mmproxy`'s verbosity - 0 is silent, 2 is loud.
- `MM_ENABLE_IPV6`: Set to something that is not `true` to disable IPv6.

On start, the Ruby script generates the `supervisord` config. This is useful to avoid `go-mmproxy` randomly dying and the actual connection getting lost. Each mapping creates a new service.

I am no firewall expert, so `setup-routing.sh` is AI generated. And so is the Github workflow - because I just wanted a proper, cross-built, container image. 

After all, this is a tool to the task. ;)

If you got any ideas, suggestions or something, feel free to open an issue ticket!

Hope this random dinky thingy helps~
