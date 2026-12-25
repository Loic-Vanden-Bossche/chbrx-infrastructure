resource "kubernetes_namespace_v1" "home_assistant" {
  metadata {
    name = "home-assistant"
    labels = {
      "app.kubernetes.io/name" = "home-assistant"
    }
  }
}
