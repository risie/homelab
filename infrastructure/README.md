# Home Lab

A secure home developer platform for learning DevSecOps and platform security engineering.
Runs on Proxmox → single container host with Docker Compose.

## Architecture

```
Proxmox
└── container-host (Ubuntu 22.04, 4 vCPU, 6GB RAM)
    ├── Docker Compose
    │   ├── forgejo-db (Postgres 16)
    │   ├── forgejo (Git + Actions)
    │   ├── forgejo-tailscale (sidecar)
    │   └── hermes (AI agent CLI/TUI)
    └── Tailscale (host-level)
```

Tailscale sidecar exposes Forgejo with HTTPS via Tailscale Serve.
Hermes is accessed via Tailscale SSH into the VM, then `docker exec` into the container.

## Project Structure

```
Homelab/
├── .gitignore
├── README.md
├── AGENTS.md
├── mise.toml                    # Pinned tools (OpenTofu, fnox) and tasks
├── fnox.toml                    # Secret references (Bitwarden), no values
├── infrastructure/              # OpenTofu → container host VM on Proxmox
│   ├── modules/vm/              # Reusable Ubuntu cloud-image VM
│   ├── stacks/container-host/   # The container host (own state, deletion-protected)
├── compose/                     # Docker Compose application stack
│   ├── docker-compose.yaml
│   ├── .env.example
│   └── tailscale/
│       └── forgejo-serve.json
└── applications/                # (kept for reference, not used)
    └── infrastructure/
        ├── platform/
        │   └── tailscale/
        └── apps/
            ├── forgejo/
            └── hermes/
```
## Credentials

OpenTofu reads its credentials from the environment, and fnox puts them there from Bitwarden, only for the `tofu` process.
Nothing secret, and no real address, is stored in this repo. `fnox.toml` (repo root) lists references, never values.

| Variable | What | Bitwarden item `proxmox tofu@pve` |
|---|---|---|
| `PROXMOX_VE_API_TOKEN` | `tofu@pve!tofu=<secret>` | password field |
| `PROXMOX_VE_ENDPOINT` | Proxmox API URL by Tailscale name, e.g. `https://proxmox.<tailnet>.ts.net:8006/` | URI field |

From the repo root:

```bash
mise install                              # once: OpenTofu and fnox, pinned in mise.toml
export BW_SESSION="$(bw unlock --raw)"    # once per terminal
mise run plan container-host              # or: mise run apply / output <stack>
bw lock                                   # when done
```

Fallback when Tailscale is down: at home, temporarily set the item's URI to the host's LAN address.

## Deploy

```bash
# 1. Provision container host
mise run init container-host    # once per stack
mise run apply container-host   # the stack is always named

# 2. SSH into the host (address from the router's DHCP reservation, or its name)
ssh ubuntu@<container-host>

# 3. Copy compose files and create .env from example
cd /opt/homelab
cp .env.example .env
nano .env

# 4. Set data directory ownership
sudo mkdir -p /mnt/data/workspace
sudo chown -R 1000:1000   /mnt/data/forgejo
sudo chown -R 999:999     /mnt/data/forgejo-db
sudo chown -R 10000:10000 /mnt/data/hermes
sudo chown -R 10000:10000 /mnt/data/workspace
sudo chown -R 0:0         /mnt/data/tailscale-state-forgejo

# 5. Start services
docker compose up -d

# 6. Authenticate the Forgejo Tailscale sidecar
docker compose logs -f forgejo-tailscale
```

## Access

After the Tailscale sidecar authenticates:
- **Forgejo:** `https://<FORGEJO_HOSTNAME>.<TAILNET_NAME>.ts.net`

**Hermes** is accessed via Tailscale SSH into the VM:
```bash
ssh ubuntu@container-host.<TAILNET_NAME>.ts.net
docker exec -it hermes hermes        # CLI
docker exec -it hermes hermes --tui  # TUI
```

Internal service communication: `http://forgejo:3000` (Docker DNS)

> Note: Tailscale SSH must be enabled on the VM and the `ubuntu` user approved in the Tailscale admin console.

## Infrastructure

Single Ubuntu VM on Proxmox using OpenTofu, through the Proxmox API only. Cloud-init uses Proxmox's built-in fields (user, SSH key, DHCP); there are no snippets and no SSH from Tofu to the host.

- **4 vCPU, 6GB RAM, 80GB disk**
- **DHCP** address, reached by name
- **QEMU guest agent** not in the stock cloud image; it moves into the golden image (the current VM still has it from the old snippet)
- Docker, Docker Compose, and Tailscale are installed manually after provisioning
- Tailscale SSH is used to access the VM for Hermes CLI/TUI

## IP Configuration

The container host gets its address from DHCP. Reach it by name (Tailscale or local DNS), not by IP.
The VM's MAC is pinned in code, so a DHCP reservation on the router gives it the same address after a rebuild.
No addresses in code.

## Applications

| Service | Purpose | Access |
|---------|---------|--------|
| Forgejo + Postgres | Git hosting, CI/CD | Tailscale Serve HTTPS |
| Hermes | AI agent (full agent, CLI/TUI) | Tailscale SSH + `docker exec` |

## Before First Deploy

Copy `.env.example` to `.env` and replace `CHANGE_ME_*` values:

```bash
cd /opt/homelab
cp .env.example .env
nano .env
```

| Variable | What to put |
|----------|-------------|
| `FORGEJO_DB_PASS` | Strong password for Postgres |
| `FORGEJO_HOSTNAME` | Tailscale machine name for Forgejo (e.g., `forgejo`) |
| `TAILNET_NAME` | Your Tailscale tailnet name (e.g., `tail1234`) |
| `TAILSCALE_AUTH_KEY` | Pre-auth key from Tailscale admin console |

The full MagicDNS hostname will be:
- Forgejo: `https://<FORGEJO_HOSTNAME>.<TAILNET_NAME>.ts.net`

## Backup

Only volumes that matter:

```bash
# Backup Forgejo data
docker compose cp forgejo:/data /backup/forgejo-data
docker compose cp forgejo-db:/var/lib/postgresql/data /backup/forgejo-db-data

# Backup Hermes data
docker compose cp hermes:/opt/data /backup/hermes-data
```

## Roadmap (Future Iterations)

- SOPS + Age for encrypted secrets in git
- Forgejo Actions runner for CI/CD
- Codeberg mirror workflow
- Authentik for SSO/OIDC
- OpenBao for secret rotation
