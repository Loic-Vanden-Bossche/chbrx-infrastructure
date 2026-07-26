resource "kubernetes_deployment_v1" "server" {
  depends_on = [
    kubernetes_deployment_v1.database,
    kubernetes_deployment_v1.valkey,
    kubernetes_deployment_v1.machine_learning
  ]

  metadata {
    name      = "immich-server"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
    labels = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "server"
    }
  }

  spec {
    replicas = 1

    strategy {
      type = "Recreate"
    }

    selector {
      match_labels = {
        "app.kubernetes.io/name"      = "immich"
        "app.kubernetes.io/component" = "server"
      }
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name"      = "immich"
          "app.kubernetes.io/component" = "server"
        }
      }

      spec {
        container {
          name  = "server"
          image = "ghcr.io/immich-app/immich-server:${var.immich_version}"

          port {
            name           = "http"
            container_port = 2283
          }

          env {
            name  = "TZ"
            value = "Europe/Paris"
          }

          env {
            name  = "DB_HOSTNAME"
            value = kubernetes_service_v1.database.metadata[0].name
          }

          env {
            name  = "DB_USERNAME"
            value = "postgres"
          }

          env {
            name  = "DB_DATABASE_NAME"
            value = "immich"
          }

          env {
            name = "DB_PASSWORD"
            value_from {
              secret_key_ref {
                name = kubernetes_secret_v1.database.metadata[0].name
                key  = "password"
              }
            }
          }

          env {
            name  = "REDIS_HOSTNAME"
            value = kubernetes_service_v1.valkey.metadata[0].name
          }

          env {
            name  = "IMMICH_MACHINE_LEARNING_URL"
            value = "http://${kubernetes_service_v1.machine_learning.metadata[0].name}:3003"
          }

          volume_mount {
            name       = "library"
            mount_path = "/data"
          }

          readiness_probe {
            http_get {
              path = "/api/server/ping"
              port = "http"
            }
            initial_delay_seconds = 20
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 12
          }

          liveness_probe {
            http_get {
              path = "/api/server/ping"
              port = "http"
            }
            initial_delay_seconds = 60
            period_seconds        = 30
            timeout_seconds       = 5
            failure_threshold     = 6
          }
        }

        volume {
          name = "library"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim_v1.library.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "server" {
  metadata {
    name      = "immich-server"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "server"
    }

    port {
      name        = "http"
      port        = 2283
      target_port = "http"
    }
  }
}
