# Homelab — Agent Context

## Goal
Build a secure home developer platform for learning DevSecOps and platform security engineering.
Runs on Proxmox → single Ubuntu container host with Docker Compose.

## Current Stack
| Service | Purpose |
|---------|---------|
| Forgejo + Postgres | Git hosting, CI/CD, repo mirror to Codeberg |
| Hermes | AI agent (full agent, CLI/TUI via Tailscale SSH) |
| Tailscale sidecar | HTTPS access to Forgejo via Tailscale Serve |

## Architecture
```
Proxmox
└── container-host (Ubuntu, 4 vCPU, 6GB RAM)
    ├── forgejo-db → forgejo → forgejo-tailscale (sidecar)
    └── hermes (AI agent CLI/TUI)

Internal: Hermes → http://forgejo:3000 (Docker DNS)
External: https://<forgejo>.<tailnet>.ts.net (Tailscale Serve)
Access:   ssh ubuntu@container-host.<tailnet>.ts.net → docker exec -it hermes hermes
```

## Rules for Agents
1. **No hardcoded secrets** — Use `.env` for real values. Keep `.env.example` with placeholders in git.
2. **Docker Compose only** — No Kubernetes, no Helm.
3. **Tailscale sidecar for web services** — Forgejo uses Tailscale Serve for HTTPS.
4. **Bind mounts to data disk** — Persistent storage on a separate virtual disk, easy to backup.
5. **Minimal configuration** — Get it working, refine later.

## Deploy Order
```bash
# SSH into container host
ssh ubuntu@$(tofu output -raw container_host_ip)

# Create .env from example and edit secrets
cd /opt/homelab
cp .env.example .env
nano .env

# Set data directory ownership
sudo mkdir -p /mnt/data/workspace
sudo chown -R 1000:1000   /mnt/data/forgejo
sudo chown -R 999:999     /mnt/data/forgejo-db
sudo chown -R 10000:10000 /mnt/data/hermes
sudo chown -R 10000:10000 /mnt/data/workspace
sudo chown -R 0:0         /mnt/data/tailscale-state-forgejo

# Start
cd /opt/homelab && docker compose up -d

# Auth Forgejo sidecar
docker compose logs -f forgejo-tailscale

# Access Hermes CLI/TUI (requires Tailscale SSH on the VM)
# ssh ubuntu@container-host.<tailnet>.ts.net
# docker exec -it hermes hermes
```

## Before Deploy
Copy `.env.example` to `.env` and fill in real values:
- `FORGEJO_DB_PASS` — Postgres password
- `FORGEJO_HOSTNAME` — Tailscale machine name for Forgejo
- `TAILNET_NAME` — Your Tailscale tailnet name
- `TAILSCALE_AUTH_KEY` — Tailscale pre-auth key

## Tailscale SSH for Hermes
Hermes runs as a full agent container with CLI/TUI access. To use it:
1. Install Tailscale on the VM and enable SSH:
   ```bash
   curl -fsSL https://tailscale.com/install.sh | sudo sh
   sudo tailscale up --ssh
   ```
2. Approve the VM's SSH access in the Tailscale admin console.
3. SSH into the VM and run Hermes:
   ```bash
   ssh ubuntu@container-host.<tailnet>.ts.net
   docker exec -it hermes hermes setup
   docker exec -it hermes hermes
   ```

## Roadmap (Future Iterations)
- SOPS + Age for encrypted secrets in git
- Forgejo Actions runner for CI/CD
- Codeberg mirror workflow
- Authentik for SSO/OIDC
- Network policies (Docker)
- OpenBao for secret rotation
