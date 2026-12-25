resource "kubernetes_namespace_v1" "paperless" {
  metadata {
    name = "paperless"
    labels = {
      "app.kubernetes.io/name" = "paperless"
    }
  }
}
