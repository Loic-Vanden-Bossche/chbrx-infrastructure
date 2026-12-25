resource "kubernetes_deployment_v1" "n8n" {
  metadata {
    name      = "n8n"
    namespace = kubernetes_namespace_v1.n8n.metadata[0].name
    labels = {
      "app.kubernetes.io/name" = "n8n"
    }
  }

  spec {
    replicas = 1

    strategy {
      type = "Recreate"
    }

    selector {
      match_labels = {
        "app.kubernetes.io/name" = "n8n"
      }
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name" = "n8n"
        }
      }

      spec {
        automount_service_account_token  = false
        termination_grace_period_seconds = 60
        node_selector = {
          "kubernetes.io/hostname" = var.node_hostname
        }

        security_context {
          fs_group               = 1000
          fs_group_change_policy = "OnRootMismatch"
          run_as_group           = 1000
          run_as_non_root        = true
          run_as_user            = 1000
        }

        init_container {
          name              = "prepare-data"
          image             = "alpine:3.24.1"
          image_pull_policy = "IfNotPresent"
          command           = ["/bin/sh", "-ec", "chown -R 1000:1000 /data && chmod 0700 /data"]

          security_context {
            run_as_user                = 0
            run_as_group               = 0
            run_as_non_root            = false
            allow_privilege_escalation = false
          }

          resources {
            requests = {
              cpu    = "5m"
              memory = "8Mi"
            }
            limits = {
              cpu    = "100m"
              memory = "64Mi"
            }
          }

          volume_mount {
            name       = "data"
            mount_path = "/data"
          }
        }

        container {
          name              = "n8n"
          image             = "docker.n8n.io/n8nio/n8n:${var.image_version}"
          image_pull_policy = "IfNotPresent"

          port {
            name           = "http"
            container_port = 5678
          }

          dynamic "env" {
            for_each = {
              TZ                                    = "Europe/Paris"
              GENERIC_TIMEZONE                      = "Europe/Paris"
              N8N_HOST                              = var.hostname
              N8N_PORT                              = "5678"
              N8N_PROTOCOL                          = "https"
              N8N_LISTEN_ADDRESS                    = "0.0.0.0"
              N8N_EDITOR_BASE_URL                   = "https://${var.hostname}/"
              N8N_WEBHOOK_URL                       = "https://${var.hostname}/"
              N8N_PROXY_HOPS                        = tostring(var.proxy_hops)
              N8N_SECURE_COOKIE                     = "true"
              N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS = "true"
              N8N_DIAGNOSTICS_ENABLED               = "false"
              DB_TYPE                               = "sqlite"
              EXECUTIONS_DATA_PRUNE                 = "true"
              EXECUTIONS_DATA_MAX_AGE               = "336"
              EXECUTIONS_DATA_PRUNE_MAX_COUNT       = "10000"
            }

            content {
              name  = env.key
              value = env.value
            }
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "256Mi"
            }
            limits = {
              cpu    = "2000m"
              memory = "2Gi"
            }
          }

          security_context {
            allow_privilege_escalation = false
            privileged                 = false
          }

          volume_mount {
            name       = "data"
            mount_path = "/home/node/.n8n"
          }

          startup_probe {
            http_get {
              path = "/healthz"
              port = "http"
            }
            period_seconds    = 10
            timeout_seconds   = 5
            failure_threshold = 60
          }

          readiness_probe {
            http_get {
              path = "/healthz/readiness"
              port = "http"
            }
            period_seconds    = 10
            timeout_seconds   = 5
            failure_threshold = 6
          }

          liveness_probe {
            http_get {
              path = "/healthz"
              port = "http"
            }
            period_seconds    = 30
            timeout_seconds   = 5
            failure_threshold = 6
          }
        }

        volume {
          name = "data"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim_v1.data.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "n8n" {
  metadata {
    name      = "n8n"
    namespace = kubernetes_namespace_v1.n8n.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/name" = "n8n"
    }

    port {
      name        = "http"
      port        = 5678
      target_port = "http"
    }

    type = "ClusterIP"
  }
}
