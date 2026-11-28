# AI Security Testing Stack

A disposable Docker workspace for Claude Code, Codex CLI, Cline, Burp MCP, and an optional local Ollama model. It is designed for **authorized security testing** with restricted runtime web access and no host credential mounts.

> [!IMPORTANT]
> Use this only on systems you own or have explicit permission to test. A Docker container reduces exposure but is not a substitute for a dedicated VM when running hostile code.

## What is included

| Component | Purpose |
| --- | --- |
| Ubuntu 24.04 sandbox | Non-root shell, Claude Code, Codex CLI, and basic security tools |
| Squid egress proxy | Allowlisted HTTP/HTTPS destinations for the sandbox |
| VS Code Dev Container | Runs the Cline extension against the container workspace |
| Optional Ollama | Local model endpoint on the internal Docker network |
| Setup and cleanup scripts | Install CTF skills, configure Burp MCP, and remove task containers |

See [architecture](docs/architecture.md), [troubleshooting](docs/troubleshooting.md), and [security policy](SECURITY.md) for the trust boundaries and operating limits.

## Requirements

- Docker Engine and Docker Compose v2 (bundled with Docker Desktop). `start.sh` also accepts an installed standalone `docker-compose` executable.
- VS Code with the Dev Containers extension if you want Cline.
- Burp Suite if you want Burp MCP.
- Claude Code and Codex accounts if you want those cloud harnesses. Plan eligibility and available models depend on each provider.
- Enough disk space for Docker images and, optionally, a local model.

## Quick start

1. Clone this repository and enter its directory:

   ```bash
   git clone https://github.com/Syntax3r/ai-security-testing-stack.git
   cd ai-security-testing-stack
   ```

   Review `proxy/allowed-domains.txt` and add only domains needed for your authorized task.

2. Put task files under `workspace/`. Keep credentials, private keys, `.env`, `.ssh`, `.aws`, and client secrets out of this directory. The startup script blocks common secret filenames, but you must inspect the contents yourself.

3. Build and start:

   ```bash
   ./start.sh
   ./compose.sh exec hunter-sandbox bash
   ```

4. From another host terminal, install the optional CTF skills and set the Claude Code Burp MCP endpoint:

   ```bash
   ./compose.sh exec -T hunter-sandbox bash < setup.sh
   ```

5. Sign in from the interactive container shell:

   ```bash
   claude
   codex login
   ```

   Follow the CLI's browser or device-code instructions. Sign-in state lives in a temporary container home and is removed with the container. Do not put tokens in `workspace/`.

6. Verify the tools:

   ```bash
   claude --version
   codex --version
   cd "$HOME" && npx skills list
   ```

   Run Codex with its own workspace sandbox where supported: `codex --sandbox workspace-write --ask-for-approval on-request`.

## Burp MCP

In Burp Suite, open **Extensions → BApp Store**, install the official **MCP Server** BApp, and enable its server. Keep automatic target approval disabled and restrict configuration editing. `setup.sh` configures Claude Code for `http://host.docker.internal:9876/sse`. Check Burp's actual endpoint and change the setup script if it differs.

Burp must listen on a Docker-reachable host interface. A listener bound only to host `127.0.0.1` often will not work from a Linux container. Restrict the reachable listener with your host firewall. Test inside the sandbox:

```bash
curl -i --max-time 5 http://host.docker.internal:9876/sse
```

A streaming SSE endpoint may keep the connection open after sending headers.

## Cline and Ollama

For Cline, open this folder in VS Code and select **Dev Containers: Reopen in Container**. Cline is installed in the remote container by `.devcontainer/devcontainer.json`.

For a local model, start Ollama and pull a model you have chosen:

```bash
./compose.sh --profile local-model up -d ollama
./compose.sh exec ollama ollama pull MODEL_NAME
```

In Cline, choose the Ollama provider, use `http://ollama:11434`, and select the downloaded model. Verify from the sandbox with `curl http://ollama:11434/api/tags`. For offline use, finish pulls and sign-ins first, then disable external tools and check your network configuration.

## Finish a task

```bash
./cleanup.sh
```

This removes the containers and Ollama model volume. Review and delete task files in `workspace/` separately. Docker images remain cached and can be removed with normal Docker commands when no longer needed.

## Network and isolation notes

The sandbox uses an internal Docker network and reaches HTTP/HTTPS destinations through a Squid proxy. The proxy allows only the hostnames listed in `proxy/allowed-domains.txt` and ports 80/443. Docker image builds and pulls use the host daemon's network outside this runtime rule. The optional host gateway route for Burp is another intentional exception; protect the host listener. See [architecture](docs/architecture.md) for details.

## Known environment issue

On a managed network that inserts a custom TLS certificate, `npm install` during the image build can fail with `SELF_SIGNED_CERT_IN_CHAIN`. Supply that environment's trusted CA to Docker using an approved local method. Do not turn off TLS verification. See [troubleshooting](docs/troubleshooting.md).

If `start.sh` reports `unknown shorthand flag: 'd' in -d`, check `docker compose version`. That error means Docker Compose is not installed or recognized. Install Compose v2 (the `docker-compose-plugin` package on supported Linux distributions) or use an existing standalone `docker-compose` executable; `start.sh` detects either command.

## License

MIT. See [LICENSE](LICENSE).
