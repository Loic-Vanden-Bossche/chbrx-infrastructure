resource "kubernetes_deployment_v1" "valkey" {
  metadata {
    name      = "immich-valkey"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
    labels = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "valkey"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        "app.kubernetes.io/name"      = "immich"
        "app.kubernetes.io/component" = "valkey"
      }
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name"      = "immich"
          "app.kubernetes.io/component" = "valkey"
        }
      }

      spec {
        container {
          name  = "valkey"
          image = "docker.io/valkey/valkey:9@sha256:4963247afc4cd33c7d3b2d2816b9f7f8eeebab148d29056c2ca4d7cbc966f2d9"

          port {
            name           = "valkey"
            container_port = 6379
          }

          readiness_probe {
            exec {
              command = ["valkey-cli", "ping"]
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }

          liveness_probe {
            exec {
              command = ["valkey-cli", "ping"]
            }
            initial_delay_seconds = 15
            period_seconds        = 30
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "valkey" {
  metadata {
    name      = "immich-valkey"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "valkey"
    }

    port {
      name        = "valkey"
      port        = 6379
      target_port = "valkey"
    }
  }
}
