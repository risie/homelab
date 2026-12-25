# The first install only. Argo CD takes over all three, and changes to them go through kubernetes/platform.
locals {
  charts = "${path.root}/../../../kubernetes/platform"
}

# The cluster has no network until Cilium runs, so it comes before Argo CD.
resource "helm_release" "cilium" {
  name              = "cilium"
  namespace         = "kube-system"
  chart             = "${local.charts}/kube-system/cilium"
  dependency_update = true

  depends_on = [module.cluster]

  lifecycle {
    ignore_changes = all
  }
}

resource "helm_release" "argocd" {
  name              = "argocd"
  namespace         = "argocd"
  create_namespace  = true
  chart             = "${local.charts}/argocd/argocd"
  dependency_update = true

  depends_on = [helm_release.cilium]

  lifecycle {
    ignore_changes = all
  }
}

# Tells Argo CD to follow this repo.
resource "helm_release" "applications" {
  name              = "applications"
  namespace         = "argocd"
  chart             = "${local.charts}/argocd/applications"
  dependency_update = true

  depends_on = [helm_release.argocd]

  lifecycle {
    ignore_changes = all
  }
}
