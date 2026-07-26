resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = "v1.21.0"
  namespace        = kubernetes_namespace_v1.cert_manager.metadata[0].name
  create_namespace = false
  atomic           = true
  cleanup_on_fail  = true
  timeout          = 600

  values = [
    yamlencode({
      crds = {
        enabled = true
        keep    = false
      }
      extraArgs = [
        "--dns01-recursive-nameservers-only",
        "--dns01-recursive-nameservers=8.8.8.8:53,1.1.1.1:53"
      ]
      global = {
        telemetry = {
          enabled = false
        }
      }
      prometheus = {
        enabled = false
      }
      webhook = {
        resources = {
          requests = {
            cpu    = "10m"
            memory = "64Mi"
          }
          limits = {
            cpu    = "100m"
            memory = "128Mi"
          }
        }
      }
      cainjector = {
        resources = {
          requests = {
            cpu    = "10m"
            memory = "64Mi"
          }
          limits = {
            cpu    = "100m"
            memory = "128Mi"
          }
        }
      }
    })
  ]
}

resource "helm_release" "letsencrypt_production_issuer" {
  depends_on = [helm_release.cert_manager]

  name      = "letsencrypt-production-issuer"
  namespace = kubernetes_namespace_v1.cert_manager.metadata[0].name
  chart     = "${path.module}/issuer-chart"

  atomic          = true
  cleanup_on_fail = true
  timeout         = 300

  values = [
    yamlencode({
      email            = var.email
      ingressClassName = var.nginx_ingress_class
    })
  ]
}
