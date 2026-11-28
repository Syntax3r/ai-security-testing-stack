# Contributing

Open an issue describing a bug or proposed change before making a large change. For a pull request, keep the scope small, explain the security impact, and include the commands you used to verify it. Never include real credentials, client data, exploit output from systems you do not own, or private targets.

Useful checks:

```bash
docker compose config -q
bash -n start.sh setup.sh cleanup.sh compose.sh
python3 -m json.tool .devcontainer/devcontainer.json >/dev/null
```

A clean-machine build and container smoke test are especially useful for Docker, Squid, and CLI-version changes. Pin or review dependency updates before merging them.
