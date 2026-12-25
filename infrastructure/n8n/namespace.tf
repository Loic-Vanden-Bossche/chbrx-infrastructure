resource "kubernetes_namespace_v1" "n8n" {
  metadata {
    name = "n8n"
    labels = {
      "app.kubernetes.io/name" = "n8n"
    }
  }
}
