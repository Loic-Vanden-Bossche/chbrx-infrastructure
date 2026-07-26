resource "kubernetes_service_v1" "matomo" {
  metadata {
    name      = "matomo"
    namespace = "analytics"
  }

  spec {
    selector = {
      app = "matomo"
    }

    port {
      port        = 80
      target_port = 80
    }

    type = "ClusterIP"
  }
}
