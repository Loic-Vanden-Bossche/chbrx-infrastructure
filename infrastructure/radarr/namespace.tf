resource "kubernetes_namespace_v1" "radarr" {
  metadata {
    name = "radarr"
    labels = {
      "app.kubernetes.io/name" = "radarr"
    }
  }
}
