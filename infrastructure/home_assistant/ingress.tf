resource "kubernetes_ingress_v1" "home_assistant" {
  metadata {
    name      = "home-assistant"
    namespace = kubernetes_namespace_v1.home_assistant.metadata[0].name
    annotations = {
      "cert-manager.io/cluster-issuer"                 = var.certificate_issuer_name
      "nginx.ingress.kubernetes.io/backend-protocol"   = "HTTP"
      "nginx.ingress.kubernetes.io/force-ssl-redirect" = "true"
      "nginx.ingress.kubernetes.io/ssl-redirect"       = "true"
      "nginx.ingress.kubernetes.io/proxy-body-size"    = "1g"
      "nginx.ingress.kubernetes.io/proxy-buffering"    = "off"
      "nginx.ingress.kubernetes.io/proxy-read-timeout" = "3600"
      "nginx.ingress.kubernetes.io/proxy-send-timeout" = "3600"
    }
  }

  spec {
    ingress_class_name = var.nginx_ingress_class

    tls {
      hosts       = [var.hostname]
      secret_name = "home-assistant-tls"
    }

    rule {
      host = var.hostname

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = kubernetes_service_v1.home_assistant.metadata[0].name
              port {
                number = 8123
              }
            }
          }
        }
      }
    }
  }
}
