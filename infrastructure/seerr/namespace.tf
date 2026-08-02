resource "kubernetes_namespace_v1" "seerr" {
  metadata {
    name = "seerr"
    labels = {
      "app.kubernetes.io/name" = "seerr"
    }
  }
}
