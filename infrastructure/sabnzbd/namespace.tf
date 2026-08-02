resource "kubernetes_namespace_v1" "sabnzbd" {
  metadata {
    name = "sabnzbd"
    labels = {
      "app.kubernetes.io/name" = "sabnzbd"
    }
  }
}
