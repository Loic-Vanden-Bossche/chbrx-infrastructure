resource "kubernetes_deployment_v1" "home_assistant" {
  metadata {
    name      = "home-assistant"
    namespace = kubernetes_namespace_v1.home_assistant.metadata[0].name
  }

  spec {
    replicas = 1

    strategy {
      type = "Recreate"
    }

    selector {
      match_labels = {
        "app.kubernetes.io/name" = "home-assistant"
      }
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name" = "home-assistant"
        }
        annotations = {
          "chbrx.com/bootstrap-checksum" = sha256(kubernetes_config_map_v1.bootstrap.data["configuration.yaml"])
        }
      }

      spec {
        automount_service_account_token  = false
        termination_grace_period_seconds = 60
        host_network                     = true
        dns_policy                       = "ClusterFirstWithHostNet"
        node_selector = {
          "kubernetes.io/hostname" = var.node_hostname
        }

        init_container {
          name              = "initialize-config"
          image             = "alpine:3.24.1"
          image_pull_policy = "IfNotPresent"
          command = [
            "/bin/sh",
            "-ec",
            "if [ ! -e /config/configuration.yaml ]; then umask 077; cp /bootstrap/configuration.yaml /config/configuration.yaml; fi"
          ]

          resources {
            requests = {
              cpu    = "5m"
              memory = "8Mi"
            }
            limits = {
              cpu    = "100m"
              memory = "32Mi"
            }
          }

          security_context {
            allow_privilege_escalation = false
          }

          volume_mount {
            name       = "config"
            mount_path = "/config"
          }
          volume_mount {
            name       = "bootstrap"
            mount_path = "/bootstrap"
            read_only  = true
          }
        }

        container {
          name              = "home-assistant"
          image             = "ghcr.io/home-assistant/home-assistant:${var.image_version}"
          image_pull_policy = "IfNotPresent"

          env {
            name  = "TZ"
            value = "Europe/Paris"
          }

          port {
            name           = "http"
            container_port = 8123
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "512Mi"
            }
            limits = {
              cpu    = "2000m"
              memory = "2Gi"
            }
          }

          # The official s6-based image starts as root; no host devices or
          # privileged mode are needed for network-based integrations.
          security_context {
            allow_privilege_escalation = false
            privileged                 = false
          }

          volume_mount {
            name       = "config"
            mount_path = "/config"
          }

          startup_probe {
            http_get {
              path = "/"
              port = "http"
            }
            period_seconds    = 10
            timeout_seconds   = 5
            failure_threshold = 90
          }

          readiness_probe {
            http_get {
              path = "/"
              port = "http"
            }
            period_seconds    = 10
            timeout_seconds   = 5
            failure_threshold = 6
          }

          liveness_probe {
            http_get {
              path = "/"
              port = "http"
            }
            period_seconds    = 30
            timeout_seconds   = 5
            failure_threshold = 6
          }
        }

        volume {
          name = "config"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim_v1.data.metadata[0].name
          }
        }
        volume {
          name = "bootstrap"
          config_map {
            name = kubernetes_config_map_v1.bootstrap.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "home_assistant" {
  metadata {
    name      = "home-assistant"
    namespace = kubernetes_namespace_v1.home_assistant.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/name" = "home-assistant"
    }

    port {
      name        = "http"
      port        = 8123
      target_port = "http"
    }

    type = "ClusterIP"
  }
}
