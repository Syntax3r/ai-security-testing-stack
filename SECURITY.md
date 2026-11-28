# Security policy

This project is intended for authorized security testing in disposable environments. It does not authorize scanning or exploitation of third-party systems.

## Reporting a vulnerability

Open a GitHub issue for a non-sensitive configuration problem. For a vulnerability that could expose credentials or bypass the isolation controls, contact the repository maintainer privately through GitHub before posting details publicly.

## Operating rules

- Do not mount host credential directories, `.env` files, SSH keys, cloud credentials, or Docker's socket.
- Use fresh task-specific credentials and revoke them after use.
- Keep the proxy allowlist scoped to necessary service and authorized target domains.
- Require manual approval for Burp targets and check tool actions before execution.
- Prefer a dedicated VM when testing hostile code or when the host has valuable secrets.

The default configuration reduces exposure; it is not a guarantee against container escape, compromised image dependencies, prompt injection, or mistakes in a host application.
