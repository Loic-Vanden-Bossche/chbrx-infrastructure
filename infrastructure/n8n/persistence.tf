resource "kubernetes_storage_class_v1" "protected" {
  metadata {
    name = "n8n-protected"
    labels = {
      "app.kubernetes.io/name"   = "n8n"
      "chbrx.com/protected-data" = "true"
    }
  }

  storage_provisioner = "kubernetes.io/no-provisioner"
  reclaim_policy      = "Retain"
  volume_binding_mode = "Immediate"
}

resource "kubernetes_persistent_volume_v1" "data" {
  lifecycle {
    prevent_destroy = true
  }

  metadata {
    name = "n8n-data"
    labels = {
      "app.kubernetes.io/name"   = "n8n"
      "chbrx.com/protected-data" = "true"
    }
  }

  spec {
    capacity = {
      storage = "10Gi"
    }
    access_modes                     = ["ReadWriteOnce"]
    persistent_volume_reclaim_policy = "Retain"
    storage_class_name               = kubernetes_storage_class_v1.protected.metadata[0].name

    persistent_volume_source {
      host_path {
        path = var.data_host_path
        type = "DirectoryOrCreate"
      }
    }

    node_affinity {
      required {
        node_selector_term {
          match_expressions {
            key      = "kubernetes.io/hostname"
            operator = "In"
            values   = [var.node_hostname]
          }
        }
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim_v1" "data" {
  lifecycle {
    prevent_destroy = true
  }

  metadata {
    name      = "n8n-data"
    namespace = kubernetes_namespace_v1.n8n.metadata[0].name
  }

  spec {
    access_modes       = ["ReadWriteOnce"]
    storage_class_name = kubernetes_storage_class_v1.protected.metadata[0].name
    volume_name        = kubernetes_persistent_volume_v1.data.metadata[0].name

    resources {
      requests = {
        storage = "10Gi"
      }
    }
  }
}
