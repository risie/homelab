# Homelab

Infrastructure as code for my Proxmox homelab, where I practise platform security engineering.

## Usage

You need [mise](https://mise.jdx.dev), [activated in your shell](https://mise.jdx.dev/getting-started.html), and the [Bitwarden CLI](https://bitwarden.com/help/cli/). mise puts every other tool on your path at a pinned version, but only inside this repo.

```bash
mise install      # once: install the tools
mise run hooks    # once: install the git pre-commit hook

unlock                     # once per terminal: open Bitwarden
cd infrastructure/stacks/<stack>
fnox exec -- tofu init     # once per stack. fnox adds the secrets, for this command only
fnox exec -- tofu plan
fnox exec -- tofu apply
```

The cluster can be thrown away and built again at any time. Everything in it is lost, and it gets new keys, so fetch the logins again:

```bash
fnox exec -- tofu destroy -suppress-forget-errors
fnox exec -- tofu apply
fnox exec -- tofu output -raw talosconfig > "$TALOSCONFIG"
talosctl kubeconfig --force "$KUBECONFIG"
```

`talosctl` and `kubectl` read their credentials from `.local/`, which git ignores. The API users, roles and tokens in Proxmox are created by hand.

## How it is built

- **Stacks and modules.** A stack is something that runs, with its own state, so a mistake in one can't reach another. A module is a reusable part with secure defaults.
- **The cluster follows git.** OpenTofu installs Cilium and Argo CD once. After that, Argo CD applies what is in `kubernetes/platform/<namespace>/<name>`, and undoes manual changes.
- **Facts are written once.** `modules/proxmox` holds what everything shares, such as the host, storage and network. No stack reads another stack's state.
- **Least privilege.** Daily work uses a narrow API token. The `proxmox` stack changes networking and host settings, so it has its own.
- **Secrets stay in Bitwarden.** [fnox](https://fnox.jdx.dev) passes them to OpenTofu only while it runs. State is local and never committed, and encrypted where it holds cluster keys.
- **Private lab network.** VMs sit on their own subnet behind the host. A VM's address comes from its ID: VM 201 is `10.10.0.201`.
- **Security rules are written down.** [policy/README.md](policy/README.md) lists the rules, why they exist and what enforces them.
- **Checked twice.** The same lint, security rules and secret scans run before each commit and in CI. Tools and actions are pinned, and Renovate proposes updates.
