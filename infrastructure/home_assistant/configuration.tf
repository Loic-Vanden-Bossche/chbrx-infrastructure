resource "kubernetes_config_map_v1" "bootstrap" {
  metadata {
    name      = "home-assistant-bootstrap"
    namespace = kubernetes_namespace_v1.home_assistant.metadata[0].name
  }

  data = {
    "configuration.yaml" = yamlencode({
      default_config = {}
      homeassistant = {
        external_url = "https://${var.hostname}"
        time_zone    = "Europe/Paris"
      }
      http = {
        use_x_forwarded_for = true
        trusted_proxies     = var.trusted_proxies
      }
    })
  }
}
