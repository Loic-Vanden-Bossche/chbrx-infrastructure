resource "kubernetes_namespace_v1" "prowlarr" {
  metadata {
    name = "prowlarr"
    labels = {
      "app.kubernetes.io/name" = "prowlarr"
    }
  }
}
