# Installed once per cluster. Argo CD takes over all three, so OpenTofu never changes or removes them.
# Changes go through kubernetes/platform.
locals {
  charts = "${path.root}/../../../kubernetes/platform"
}

resource "terraform_data" "new_cluster" {
  triggers_replace = module.cluster.id
}

# The cluster has no network until Cilium runs, so it comes before Argo CD.
resource "helm_release" "cilium" {
  name              = "cilium"
  namespace         = "kube-system"
  chart             = "${local.charts}/kube-system/cilium"
  dependency_update = true

  depends_on = [module.cluster]

  lifecycle {
    ignore_changes       = all
    destroy              = false
    replace_triggered_by = [terraform_data.new_cluster]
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
    ignore_changes       = all
    destroy              = false
    replace_triggered_by = [terraform_data.new_cluster]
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
    ignore_changes       = all
    destroy              = false
    replace_triggered_by = [terraform_data.new_cluster]
  }
}
