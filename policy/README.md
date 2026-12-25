# Security rules

What everything in this repo has to follow. Breaking a rule needs a comment that says why. "Not yet" is a known gap.

| ID | Rule | Why | Enforced by |
|---|---|---|---|
| **Network** | | | |
| NET-001 | Pods can't reach or be reached by anything until a policy allows it | One hacked pod can't move to the next | Not yet |
| NET-002 | Allowed traffic names both sides and the port, also for traffic out of the cluster | Stolen data needs a way out | Not yet |
| NET-003 | Only the admin's computer and the nodes reach the Talos and Kubernetes APIs | They control everything | Not yet |
| NET-004 | Web traffic comes in through one entrance, with TLS | One place to protect and log | Not yet |
| **Pods** | | | |
| POD-001 | Pods meet the [baseline](https://kubernetes.io/docs/concepts/security/pod-security-standards/#baseline) level: no privileged pods, no access to the node | A pod must not control its node | Talos default, except `kube-system` |
| POD-002 | Our own apps meet the [restricted](https://kubernetes.io/docs/concepts/security/pod-security-standards/#restricted) level: no root, no extra Linux capabilities | Makes a break-in much less useful | Kyverno, except `kube-system` |
| POD-003 | Images have a fixed version and come from known registries | We run what we reviewed | Kyverno, except `kube-system` |
| POD-004 | Containers ask for CPU and memory, and have a memory limit | One app can't starve the node | Kyverno, except `kube-system` |
| POD-005 | Pods get no Kubernetes API token unless they use it | A hacked pod can't talk to the API | Not yet |
| **Access** | | | |
| ACC-001 | Changes in the cluster go through git | Every change is reviewed and can be undone | Argo CD, for what it manages |
| ACC-002 | Admin credentials are for emergencies only | Daily work needs less | Not yet |
| ACC-003 | No secrets in git | The repo is public | betterleaks |
| **Proxmox** | | | |
| PVE-001 | Every VM network card has the firewall switched on | Rules outside the VM hold even if the VM is taken over | Conftest checks the setting. The firewall rules: not yet |
| PVE-002 | OpenTofu verifies Proxmox's certificate | Otherwise something else can pose as Proxmox and take the token | Not yet |
| PVE-003 | VMs use Secure Boot | Only signed operating systems start | The image in `modules/talos-image`. A check: not yet |

Kyverno checks each rule twice: before a commit with `mise run policies`, and in the cluster, where it refuses what breaks one.

## Add a rule

Rules for pods are in `kubernetes/platform/kyverno/policies`. For Proxmox, write it in `proxmox.rego` with a title and a reason, and a test for code that passes and code that fails in `proxmox_test.rego`. Then run:

```bash
conftest verify
mise run lint
```

Use `deny` to block a commit, and `warn` for a known gap that can't be fixed yet.
