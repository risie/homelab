# Load OpenTofu credentials into the current shell. Nothing secret lives in this repo.
# Usage (from infrastructure/): source scripts/tofu-env.sh
# Needs: Bitwarden CLI (bw), logged in once with `bw login`.
# Lock the vault again when done: bw lock

export BW_SESSION="${BW_SESSION:-$(bw unlock --raw)}"

# API token for tofu@pve, format: tofu@pve!tofu=<secret>
export PROXMOX_VE_API_TOKEN="$(bw get password 'proxmox tofu@pve')"

# Proxmox API URL by Tailscale name, e.g. https://proxmox.<tailnet>.ts.net:8006/
export PROXMOX_VE_ENDPOINT="$(bw get uri 'proxmox tofu@pve')"

