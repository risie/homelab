# The cluster has no network until Cilium runs, so OpenTofu installs it and not something inside the cluster.
resource "helm_release" "cilium" {
  name       = "cilium"
  namespace  = "kube-system"
  repository = "https://helm.cilium.io"
  chart      = "cilium"
  version    = "1.20.6"
  values     = [file("${path.module}/cilium.yaml")]

  depends_on = [module.cluster]
}
