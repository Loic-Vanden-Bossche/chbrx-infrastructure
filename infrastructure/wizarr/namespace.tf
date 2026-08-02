resource "kubernetes_namespace_v1" "wizarr" {
  metadata {
    name = "wizarr"
    labels = {
      "app.kubernetes.io/name" = "wizarr"
    }
  }
}
