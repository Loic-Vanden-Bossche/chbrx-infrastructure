resource "kubernetes_persistent_volume_claim_v1" "queue" {
  metadata {
    name      = "postfix-queue"
    namespace = local.namespace
  }
  spec {
    access_modes       = ["ReadWriteOnce"]
    storage_class_name = "local-path"
    resources {
      requests = { storage = "1Gi" }
    }
  }
  wait_until_bound = false
  lifecycle { prevent_destroy = true }
}

resource "kubernetes_config_map_v1" "postfix" {
  metadata {
    name      = "postfix"
    namespace = local.namespace
  }
  data = {
    "start.sh" = file("${path.module}/postfix/start.sh")
    "main.cf"  = file("${path.module}/postfix/main.cf")
    "tls.crt"  = module.keys.certificate
    clients    = join("", [for app, client in local.clients : "${client.port} ${local.senders[app]}\n"])
  }
}

resource "kubernetes_deployment_v1" "postfix" {
  depends_on = [kubernetes_network_policy_v1.postfix]
  metadata {
    name      = "postfix"
    namespace = local.namespace
  }
  spec {
    replicas = 1
    strategy { type = "Recreate" }
    selector { match_labels = local.labels }
    template {
      metadata {
        labels = local.labels
        annotations = {
          "checksum/config"         = sha256(jsonencode(kubernetes_config_map_v1.postfix.data))
          "smtp.chbrx.com/revision" = tostring(var.credential_revision)
        }
      }
      spec {
        automount_service_account_token = false
        enable_service_links            = false
        security_context {
          seccomp_profile { type = "RuntimeDefault" }
        }
        container {
          name    = "postfix"
          image   = "boky/postfix:v5.2.1-debian@sha256:0632783c64183446c4edeae9092a2e015fdc0c4e8a3976bdf8878a7fc2146361"
          command = ["/bin/sh", "/config/start.sh"]
          security_context {
            allow_privilege_escalation = false
            capabilities {
              drop = ["ALL"]
              add  = ["CHOWN", "DAC_OVERRIDE", "FOWNER", "SETGID", "SETUID", "KILL", "SYS_CHROOT"]
            }
          }
          resources {
            requests = { cpu = "25m", memory = "64Mi" }
            limits   = { cpu = "500m", memory = "192Mi" }
          }
          readiness_probe {
            tcp_socket { port = local.clients.hollybike.port }
            period_seconds = 15
          }
          liveness_probe {
            tcp_socket { port = local.clients.hollybike.port }
            initial_delay_seconds = 30
            period_seconds        = 60
          }
          dynamic "volume_mount" {
            for_each = { config = "/config", keys = "/keys", secrets = "/secrets", queue = "/var/spool/postfix" }
            content {
              name       = volume_mount.key
              mount_path = volume_mount.value
              read_only  = volume_mount.key != "queue"
            }
          }
        }
        volume {
          name = "config"
          config_map { name = kubernetes_config_map_v1.postfix.metadata[0].name }
        }
        dynamic "volume" {
          for_each = { keys = module.keys.server_secret, secrets = module.keys.upstream_secret }
          content {
            name = volume.key
            secret {
              secret_name  = volume.value
              default_mode = "0400"
            }
          }
        }
        volume {
          name = "queue"
          persistent_volume_claim { claim_name = kubernetes_persistent_volume_claim_v1.queue.metadata[0].name }
        }
      }
    }
  }
}

module "keys" {
  source              = "./keys"
  project_id          = var.project_id
  credential_revision = var.credential_revision
  namespace           = local.namespace
  host                = local.host
}
