resource "kubernetes_namespace_v1" "immich" {
  metadata {
    name = "immich"
  }
}
