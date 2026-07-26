resource "kubernetes_ingress_v1" "immich" {
  metadata {
    name      = "immich"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
    annotations = {
      "cert-manager.io/cluster-issuer"                 = var.certificate_issuer_name
      "nginx.ingress.kubernetes.io/backend-protocol"   = "HTTP"
      "nginx.ingress.kubernetes.io/force-ssl-redirect" = "true"
      "nginx.ingress.kubernetes.io/proxy-body-size"    = "0"
      "nginx.ingress.kubernetes.io/proxy-read-timeout" = "600"
      "nginx.ingress.kubernetes.io/proxy-send-timeout" = "600"
      "nginx.ingress.kubernetes.io/ssl-redirect"       = "true"
    }
  }

  spec {
    ingress_class_name = var.nginx_ingress_class

    tls {
      hosts       = ["immich.chbrx.com"]
      secret_name = "immich-tls"
    }

    rule {
      host = "immich.chbrx.com"

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = kubernetes_service_v1.server.metadata[0].name
              port {
                number = 2283
              }
            }
          }
        }
      }
    }
  }
}
