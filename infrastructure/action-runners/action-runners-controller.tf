resource "helm_release" "arc" {
  name             = "arc"
  namespace        = kubernetes_namespace_v1.actions_runner_system.metadata[0].name
  create_namespace = false

  repository = "oci://ghcr.io/actions/actions-runner-controller-charts"
  chart      = "gha-runner-scale-set-controller"
  version    = "0.14.2"
}
