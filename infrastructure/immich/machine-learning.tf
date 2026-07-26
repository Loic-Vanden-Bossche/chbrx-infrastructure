resource "kubernetes_deployment_v1" "machine_learning" {
  metadata {
    name      = "immich-machine-learning"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
    labels = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "machine-learning"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        "app.kubernetes.io/name"      = "immich"
        "app.kubernetes.io/component" = "machine-learning"
      }
    }

    template {
      metadata {
        labels = {
          "app.kubernetes.io/name"      = "immich"
          "app.kubernetes.io/component" = "machine-learning"
        }
      }

      spec {
        container {
          name  = "machine-learning"
          image = "ghcr.io/immich-app/immich-machine-learning:${var.immich_version}"

          port {
            name           = "http"
            container_port = 3003
          }

          volume_mount {
            name       = "model-cache"
            mount_path = "/cache"
          }
        }

        volume {
          name = "model-cache"
          empty_dir {}
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "machine_learning" {
  metadata {
    name      = "immich-machine-learning"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "machine-learning"
    }

    port {
      name        = "http"
      port        = 3003
      target_port = "http"
    }
  }
}
