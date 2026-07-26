resource "kubernetes_secret_v1" "matomo_db" {
  metadata {
    name      = "matomo-db-secret"
    namespace = "analytics"
  }

  data = {
    username = base64encode("matomo_user")
    password = base64encode("matomo_password")
  }

  type = "Opaque"
}
