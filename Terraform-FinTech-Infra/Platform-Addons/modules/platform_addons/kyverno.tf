# kyverno.tf: Kyverno policy engine. Blocks or fixes Kubernetes objects that break our rules.

resource "helm_release" "kyverno" {
  name       = "kyverno"
  repository = "https://kyverno.github.io/kyverno"
  chart      = "kyverno"
  version    = var.chart_versions.kyverno
  namespace  = kubernetes_namespace_v1.platform_tools.metadata[0].name

  values = [yamlencode({
    # Admission controller checks every request. 3 copies so it never goes down.
    admissionController = {
      replicas     = 3
      nodeSelector = local.core_nodes
    }
    backgroundController = { nodeSelector = local.core_nodes }
    cleanupController    = { nodeSelector = local.core_nodes }
    reportsController    = { nodeSelector = local.core_nodes }

    # Short job the chart runs on uninstall (removes Kyverno's webhooks so they don't block the cluster)
    webhooksCleanup = { nodeSelector = local.core_nodes }
  })]
}
