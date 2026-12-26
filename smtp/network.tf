locals {
  namespace = kubernetes_namespace_v1.smtp.metadata[0].name
  labels    = { "app.kubernetes.io/name" = "postfix" }
  host      = "postfix.chbrx-smtp.svc.cluster.local"
}

resource "kubernetes_namespace_v1" "smtp" {
  metadata { name = "chbrx-smtp" }
  lifecycle { prevent_destroy = true }
}

resource "kubernetes_service_v1" "smtp" {
  metadata {
    name      = "postfix"
    namespace = local.namespace
  }
  spec {
    type     = "ClusterIP"
    selector = local.labels
    dynamic "port" {
      for_each = local.clients
      content {
        name        = port.key
        port        = port.value.port
        target_port = port.value.port
      }
    }
  }
}

resource "kubernetes_network_policy_v1" "postfix" {
  depends_on = [scaleway_tem_domain_validation.sender]
  metadata {
    name      = "postfix"
    namespace = local.namespace
  }
  spec {
    pod_selector { match_labels = local.labels }
    policy_types = ["Ingress", "Egress"]
    dynamic "ingress" {
      for_each = local.published
      content {
        from {
          namespace_selector { match_labels = { "kubernetes.io/metadata.name" = ingress.value.namespace } }
          pod_selector { match_labels = { "smtp.chbrx.com/client" = ingress.key } }
        }
        ports {
          protocol = "TCP"
          port     = ingress.value.port
        }
      }
    }
    egress {
      to {
        namespace_selector { match_labels = { "kubernetes.io/metadata.name" = "kube-system" } }
        pod_selector { match_labels = { "k8s-app" = "kube-dns" } }
      }
      dynamic "ports" {
        for_each = toset(["TCP", "UDP"])
        content {
          port     = 53
          protocol = ports.value
        }
      }
    }
    egress {
      to {
        ip_block {
          cidr   = "0.0.0.0/0"
          except = ["0.0.0.0/8", "10.0.0.0/8", "100.64.0.0/10", "127.0.0.0/8", "169.254.0.0/16", "172.16.0.0/12", "192.168.0.0/16", "224.0.0.0/4", "240.0.0.0/4"]
        }
      }
      ports {
        protocol = "TCP"
        port     = 587
      }
    }
  }
}

# Public trust anchor and connection settings only. All four apps opt in on their own workloads.
resource "kubernetes_config_map_v1" "client" {
  for_each   = local.published
  depends_on = [scaleway_tem_domain_validation.sender, kubernetes_deployment_v1.postfix]
  metadata {
    name      = "chbrx-smtp-${each.key}"
    namespace = each.value.namespace
  }
  data = {
    SMTP_URL      = local.host
    SMTP_PORT     = tostring(each.value.port)
    SMTP_SENDER   = local.senders[each.key]
    SMTP_STARTTLS = "true"
    SMTP_CA_PEM   = module.keys.ca
  }
}
