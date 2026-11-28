# Troubleshooting

## `unknown shorthand flag: 'd' in -d`

Docker is not recognizing the `compose` subcommand. Check `docker compose version`. Install Docker Compose v2 (included with Docker Desktop, or the `docker-compose-plugin` package on supported Linux distributions). If you already have a standalone `docker-compose` executable, `start.sh` will use it automatically. Run `./compose.sh version` to confirm the command this project can use.

## Build reports `SELF_SIGNED_CERT_IN_CHAIN`

A corporate or managed network may intercept TLS. Supply your organization's CA certificate to the Docker build using a trusted, environment-specific method. Do not disable npm TLS checks or commit the certificate/private credentials to this repository. Build again on a normally trusted network if that is simpler.

## Proxy exits immediately

Run `docker compose logs egress-proxy`. The proxy needs to read `proxy/squid.conf` and `proxy/allowed-domains.txt`, and write its PID to its temporary `/tmp`. Repository files should be readable by containers. `pinger_enable off` is required because the proxy has no raw-socket capability.

## Downloads or sign-in fail inside the sandbox

Check `docker compose ps`, then test an allowed domain through the proxy. Review the requested destination in `docker compose logs egress-proxy`. Add the minimum domain needed to `proxy/allowed-domains.txt` and restart the proxy. Some browser callback flows are incompatible with container networking; use a provider-supported device-code flow if offered.

## Burp MCP cannot be reached

Verify the BApp is installed, running, and showing the configured endpoint. On Linux, `host.docker.internal` resolves to a host gateway; Burp bound only to `127.0.0.1` often cannot be reached from the container. Bind Burp to a Docker-reachable host interface and restrict its listener with the host firewall. Never expose it publicly. Test from the sandbox with `curl -i --max-time 5 http://host.docker.internal:9876/sse`.

## Cline cannot find Ollama

Start `docker compose --profile local-model up -d ollama`, pull a model, and choose Cline's Ollama provider with base URL `http://ollama:11434`. The model pull requires network access through the proxy. Check `curl http://ollama:11434/api/tags` inside the sandbox.

## Permission denied writing task files

The sandbox user has UID/GID `1000:1000`. Ensure `workspace/` is writable by that UID on your host. Avoid broad host mounts. Files generated in the temporary home vanish on cleanup.
