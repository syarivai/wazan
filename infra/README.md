# infra

- `dev/` — docker-compose for local dependencies (database, mail catcher).
- `server/` — provisioning scripts, reverse-proxy config, systemd units and backup scripts for the one
  self-hosted server (ADR-0003). Every procedure here has a runbook in `docs/how-to/runbooks/`.
