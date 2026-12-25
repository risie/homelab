# Agent instructions

Read `README.md` first for how the repo is built and used.

- This repo is public. Never commit secrets, state, or addresses and names from the home network. The lab range `10.10.0.0/24` is fine.
- Don't run `apply` or `destroy`. Propose the change and let the owner run it.
- Use the tool versions in `mise.toml`, and pin every new tool, provider, image and action.
- Don't read `.local/`. It holds cluster admin credentials.
- Follow established OpenTofu patterns. Shared settings belong in a module, and stacks stay short.
- Don't loosen a secure default without a comment that says why.
- Don't grant a Proxmox token more than the failing call needs.
- Before you finish, run `mise run lint` and `mise run leaks`.
- Keep docs short: write what the code can't show, such as why. No file trees, plans or copies of the code.
