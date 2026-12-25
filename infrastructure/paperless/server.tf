resource "kubernetes_config_map_v1" "initialization" {
  metadata {
    name      = "paperless-initialization"
    namespace = kubernetes_namespace_v1.paperless.metadata[0].name
  }

  data = {
    "initialize.py" = file("${path.module}/initialize.py")
  }
}

resource "kubernetes_deployment_v1" "paperless" {
  metadata {
    name      = "paperless"
    namespace = kubernetes_namespace_v1.paperless.metadata[0].name
    labels = {
      "app.kubernetes.io/name" = "paperless"
    }
  }

  spec {
    replicas = 1

    strategy {
      type = "Recreate"
    }

    selector {
      match_labels = {
        "app.kubernetes.io/name" = "paperless"
      }
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name" = "paperless"
        }
        annotations = {
          "chbrx.com/initialization-checksum" = sha256(kubernetes_config_map_v1.initialization.data["initialize.py"])
        }
      }

      spec {
        automount_service_account_token = false
        # Avoid service environment variables such as PAPERLESS_PORT=tcp://...
        # colliding with application settings. Service discovery uses DNS.
        enable_service_links             = false
        termination_grace_period_seconds = 120
        node_selector = {
          "kubernetes.io/hostname" = var.node_hostname
        }

        init_container {
          name              = "initialize-storage"
          image             = "ghcr.io/paperless-ngx/paperless-ngx:${var.image_version}"
          image_pull_policy = "IfNotPresent"
          command           = ["python3", "/bootstrap/initialize.py"]

          security_context {
            run_as_user                = 0
            run_as_group               = 0
            allow_privilege_escalation = false
          }

          resources {
            requests = {
              cpu    = "10m"
              memory = "64Mi"
            }
            limits = {
              cpu    = "250m"
              memory = "128Mi"
            }
          }

          volume_mount {
            name       = "persistent"
            mount_path = "/persistent"
          }
          volume_mount {
            name       = "initialization"
            mount_path = "/bootstrap"
            read_only  = true
          }
        }

        container {
          name              = "broker"
          image             = "docker.io/valkey/valkey:${var.valkey_version}"
          image_pull_policy = "IfNotPresent"
          command           = ["valkey-server"]
          args = [
            "--bind", "127.0.0.1",
            "--protected-mode", "yes",
            "--appendonly", "yes",
            "--dir", "/data"
          ]

          security_context {
            run_as_user                = 1000
            run_as_group               = 1000
            run_as_non_root            = true
            allow_privilege_escalation = false
            capabilities {
              drop = ["ALL"]
            }
          }

          resources {
            requests = {
              cpu    = "10m"
              memory = "64Mi"
            }
            limits = {
              cpu    = "250m"
              memory = "256Mi"
            }
          }

          volume_mount {
            name       = "persistent"
            mount_path = "/data"
            sub_path   = "broker"
          }

          readiness_probe {
            exec {
              command = ["valkey-cli", "ping"]
            }
            period_seconds  = 10
            timeout_seconds = 3
          }

          liveness_probe {
            exec {
              command = ["valkey-cli", "ping"]
            }
            initial_delay_seconds = 30
            period_seconds        = 30
            timeout_seconds       = 3
            failure_threshold     = 6
          }
        }

        container {
          name              = "paperless"
          image             = "ghcr.io/paperless-ngx/paperless-ngx:${var.image_version}"
          image_pull_policy = "IfNotPresent"

          port {
            name           = "http"
            container_port = 8000
          }

          dynamic "env" {
            for_each = {
              TZ                           = "Europe/Paris"
              PAPERLESS_TIME_ZONE          = "Europe/Paris"
              PAPERLESS_PORT               = "8000"
              PAPERLESS_URL                = "https://${var.hostname}"
              PAPERLESS_ALLOWED_HOSTS      = var.hostname
              PAPERLESS_REDIS              = "redis://127.0.0.1:6379"
              PAPERLESS_DBENGINE           = "sqlite"
              PAPERLESS_SECRET_KEY_FILE    = "/usr/src/paperless/data/secret-key"
              PAPERLESS_OCR_LANGUAGE       = "fra+eng"
              PAPERLESS_TASK_WORKERS       = "1"
              PAPERLESS_THREADS_PER_WORKER = "2"
              PAPERLESS_PROXY_SSL_HEADER   = jsonencode(["HTTP_X_FORWARDED_PROTO", "https"])
              USERMAP_UID                  = "1000"
              USERMAP_GID                  = "1000"
            }

            content {
              name  = env.key
              value = env.value
            }
          }

          # The official s6 image starts as root and drops the application to
          # USERMAP_UID/GID after checking ownership of the persistent folders.
          security_context {
            allow_privilege_escalation = false
            privileged                 = false
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "512Mi"
            }
            limits = {
              cpu    = "2000m"
              memory = "3Gi"
            }
          }

          dynamic "volume_mount" {
            for_each = toset(["data", "media", "consume", "export"])

            content {
              name       = "persistent"
              mount_path = "/usr/src/paperless/${volume_mount.value}"
              sub_path   = volume_mount.value
            }
          }

          startup_probe {
            http_get {
              path = "/"
              port = "http"
              http_header {
                name  = "Host"
                value = "localhost"
              }
            }
            period_seconds    = 10
            timeout_seconds   = 5
            failure_threshold = 90
          }

          readiness_probe {
            http_get {
              path = "/"
              port = "http"
              http_header {
                name  = "Host"
                value = "localhost"
              }
            }
            period_seconds    = 10
            timeout_seconds   = 5
            failure_threshold = 6
          }

          liveness_probe {
            http_get {
              path = "/"
              port = "http"
              http_header {
                name  = "Host"
                value = "localhost"
              }
            }
            period_seconds    = 30
            timeout_seconds   = 5
            failure_threshold = 6
          }
        }

        volume {
          name = "persistent"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim_v1.data.metadata[0].name
          }
        }

        volume {
          name = "initialization"
          config_map {
            name = kubernetes_config_map_v1.initialization.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "paperless" {
  metadata {
    name      = "paperless"
    namespace = kubernetes_namespace_v1.paperless.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/name" = "paperless"
    }

    port {
      name        = "http"
      port        = 8000
      target_port = "http"
    }

    type = "ClusterIP"
  }
}
