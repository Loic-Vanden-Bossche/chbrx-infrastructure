resource "helm_release" "loki" {
  name       = "loki"
  namespace  = kubernetes_namespace_v1.monitoring.metadata[0].name
  repository = "https://grafana.github.io/helm-charts"
  chart      = "loki"
  version    = "7.1.0"

  create_namespace = false
  atomic           = true
  cleanup_on_fail  = true
  timeout          = 600

  values = [
    yamlencode({
      deploymentMode = "SingleBinary"

      singleBinary = {
        replicas = 1
        persistence = {
          enabled      = true
          storageClass = "local-path"
          accessModes  = ["ReadWriteOnce"]
          size         = "50Gi"
        }
      }

      chunksCache = {
        enabled = false
      }

      resultsCache = {
        enabled = false
      }

      backend = {
        replicas = 0
      }

      read = {
        replicas = 0
      }

      write = {
        replicas = 0
      }

      loki = {
        auth_enabled = false

        ingester = {
          lifecycler = {
            ring = {
              replication_factor = 1
            }
          }
        }

        storage = {
          type = "filesystem"
          filesystem = {
            chunks_directory = "/var/loki/chunks"
            rules_directory  = "/var/loki/rules"
          }
        }

        schemaConfig = {
          configs = [
            {
              from         = "2025-04-01" # <-- any date before today
              store        = "tsdb"
              object_store = "filesystem"
              schema       = "v13"
              index = {
                prefix = "index_"
                period = "24h"
              }
            }
          ]
        }

        compactor = {
          working_directory    = "/var/loki/compactor"
          retention_enabled    = true
          delete_request_store = "filesystem"
        }

        limits_config = {
          retention_period          = "336h" # 14 days
          allow_structured_metadata = true
          ingestion_rate_strategy   = "global"
        }

      }
    })
  ]
}
