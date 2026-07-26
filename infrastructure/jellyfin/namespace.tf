resource "kubernetes_namespace_v1" "jellyfin" {
  metadata {
    name = "jellyfin"
  }
}
