resource "kubernetes_deployment_v1" "jellyfin" {
  metadata {
    name      = "jellyfin"
    namespace = kubernetes_namespace_v1.jellyfin.metadata[0].name
    labels = {
      "app.kubernetes.io/name" = "jellyfin"
    }
  }

  spec {
    replicas = 1

    strategy {
      type = "Recreate"
    }

    selector {
      match_labels = {
        "app.kubernetes.io/name" = "jellyfin"
      }
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name" = "jellyfin"
        }
      }

      spec {
        security_context {
          fs_group = 1000
        }

        container {
          name              = "jellyfin"
          image             = "jellyfin/jellyfin:${var.jellyfin_version}"
          image_pull_policy = "IfNotPresent"

          port {
            name           = "http"
            container_port = 8096
          }

          env {
            name  = "TZ"
            value = "Europe/Paris"
          }

          resources {
            requests = {
              cpu    = "250m"
              memory = "512Mi"
            }
            limits = {
              memory = "4Gi"
            }
          }

          volume_mount {
            name       = "config"
            mount_path = "/config"
          }

          volume_mount {
            name       = "media"
            mount_path = "/media"
          }

          volume_mount {
            name       = "cache"
            mount_path = "/cache"
          }

          readiness_probe {
            http_get {
              path = "/health"
              port = "http"
            }
            initial_delay_seconds = 20
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 12
          }

          liveness_probe {
            http_get {
              path = "/health"
              port = "http"
            }
            initial_delay_seconds = 60
            period_seconds        = 30
            timeout_seconds       = 5
            failure_threshold     = 6
          }
        }

        volume {
          name = "config"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim_v1.config.metadata[0].name
          }
        }

        volume {
          name = "media"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim_v1.media.metadata[0].name
          }
        }

        volume {
          name = "cache"
          empty_dir {}
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "jellyfin" {
  metadata {
    name      = "jellyfin"
    namespace = kubernetes_namespace_v1.jellyfin.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/name" = "jellyfin"
    }

    port {
      name        = "http"
      port        = 8096
      target_port = "http"
    }
  }
}
