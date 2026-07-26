resource "kubernetes_secret_v1" "database" {
  metadata {
    name      = "immich-database"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
  }

  type = "Opaque"

  data = {
    password = var.db_password
  }
}

resource "kubernetes_deployment_v1" "database" {
  metadata {
    name      = "immich-postgres"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
    labels = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "database"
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
        "app.kubernetes.io/component" = "database"
      }
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name"      = "immich"
          "app.kubernetes.io/component" = "database"
        }
      }

      spec {
        container {
          name  = "postgres"
          image = "ghcr.io/immich-app/postgres:14-vectorchord0.4.3-pgvectors0.2.0@sha256:bcf63357191b76a916ae5eb93464d65c07511da41e3bf7a8416db519b40b1c23"

          port {
            name           = "postgres"
            container_port = 5432
          }

          env {
            name  = "POSTGRES_USER"
            value = "postgres"
          }

          env {
            name  = "POSTGRES_DB"
            value = "immich"
          }

          env {
            name  = "POSTGRES_INITDB_ARGS"
            value = "--data-checksums"
          }

          env {
            name  = "DB_STORAGE_TYPE"
            value = "HDD"
          }

          env {
            name = "POSTGRES_PASSWORD"
            value_from {
              secret_key_ref {
                name = kubernetes_secret_v1.database.metadata[0].name
                key  = "password"
              }
            }
          }

          volume_mount {
            name       = "database"
            mount_path = "/var/lib/postgresql/data"
          }

          volume_mount {
            name       = "shared-memory"
            mount_path = "/dev/shm"
          }

          readiness_probe {
            exec {
              command = ["pg_isready", "--dbname=immich", "--username=postgres"]
            }
            initial_delay_seconds = 10
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 6
          }

          liveness_probe {
            exec {
              command = ["pg_isready", "--dbname=immich", "--username=postgres"]
            }
            initial_delay_seconds = 30
            period_seconds        = 30
            timeout_seconds       = 5
            failure_threshold     = 6
          }
        }

        volume {
          name = "database"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim_v1.database.metadata[0].name
          }
        }

        volume {
          name = "shared-memory"
          empty_dir {
            medium     = "Memory"
            size_limit = "128Mi"
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "database" {
  metadata {
    name      = "immich-postgres"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "database"
    }

    port {
      name        = "postgres"
      port        = 5432
      target_port = "postgres"
    }
  }
}
