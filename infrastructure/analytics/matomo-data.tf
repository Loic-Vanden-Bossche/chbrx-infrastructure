resource "kubernetes_persistent_volume_claim_v1" "matomo_data" {
  wait_until_bound = false

  metadata {
    name      = "matomo-data"
    namespace = "analytics"
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "5Gi"
      }
    }
  }
}

