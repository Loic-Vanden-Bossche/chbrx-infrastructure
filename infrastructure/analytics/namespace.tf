resource "kubernetes_namespace_v1" "analytics" {
  metadata {
    name = "analytics"
  }
}
