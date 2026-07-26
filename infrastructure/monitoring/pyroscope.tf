resource "helm_release" "pyroscope" {
  name       = "pyroscope"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  repository = "https://grafana.github.io/helm-charts"
  chart      = "pyroscope"
  version    = "2.2.0"

  create_namespace = false

  values = [
    yamlencode({
      service = {
        type = "ClusterIP"
      }
      persistence = {
        enabled      = true
        storageClass = "local-path"
        accessModes  = ["ReadWriteOnce"]
        size         = "10Gi"
      }
    })
  ]
}
