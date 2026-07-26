resource "kubernetes_namespace_v1" "nginx_ingress" {
  metadata {
    name = "ingress-nginx"
  }
}
