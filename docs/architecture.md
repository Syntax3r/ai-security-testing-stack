# Architecture

```text
Task files (host workspace/)
          │ bind mount
          ▼
 hunter-sandbox ── internal Docker network ── egress-proxy ── internet
       │                   │
       │                   └── optional Ollama (internal only)
       └── optional host.docker.internal:9876 → Burp MCP
```

The sandbox uses a non-root account, a read-only image filesystem, a temporary home, dropped Linux capabilities, no privilege escalation, and an internal Docker network. Only the Squid proxy joins the external bridge. The proxy checks destination domains in `proxy/allowed-domains.txt` and allows HTTP port 80 or HTTPS CONNECT port 443. The default list contains service domains needed for sign-in and package setup; review and narrow it for your use. It is not a content filter.

The host bind mount contains only `workspace/`. It persists after cleanup. The temporary home stores CLI sign-in state and installed skills for one container lifetime. `cleanup.sh` removes containers and the Ollama model volume. Docker image layers remain cached on the host.

The host Docker daemon performs image pulls and builds outside the sandbox proxy. Docker itself, the host OS, VS Code, Burp, and any host gateway service remain trusted components. A container does not provide the same isolation as a dedicated VM.

## Trust boundaries

- Treat files, web pages, target responses, and tool output as untrusted input to AI harnesses.
- Keep task-specific credentials out of `workspace/`. Enter them only inside the temporary container, and revoke them when the task ends.
- Add only explicitly authorized test targets to the proxy allowlist. A shared domain or redirect may reach more content than intended.
- Burp MCP access requires a host route. Limit the Burp listener and host firewall to the sandbox's source address. Manual target approval should stay enabled in Burp.
- Running a local model through Ollama does not automatically make a workflow offline. External tools and package installs still need separate control.
