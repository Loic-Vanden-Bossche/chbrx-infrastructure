module "action_runners" {
  depends_on = [module.cert_manager]

  source = "./action-runners"

  image           = var.runner_image
  repository_name = var.repository_name
  github_pat      = var.github_pat
  ghcr_username   = var.ghcr_username
  ghcr_token      = var.ghcr_token
}

module "cert_manager" {
  depends_on = [module.network]

  source = "./cert_manager"

  nginx_ingress_class = module.nginx.ingress_class
  email               = var.certificate_email
}

module "monitoring" {
  depends_on = [module.storage]

  source = "./monitoring"

  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

module "analytics" {
  depends_on = [module.nginx]

  source = "./analytics"

  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

module "immich" {
  depends_on = [
    module.storage,
    module.nginx,
    module.cert_manager
  ]

  source = "./immich"

  db_password             = var.immich_db_password
  immich_version          = var.immich_version
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

module "jellyfin" {
  depends_on = [
    module.storage,
    module.nginx,
    module.cert_manager
  ]

  source = "./jellyfin"

  jellyfin_version        = var.jellyfin_version
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

module "storage" {
  depends_on = [module.network]

  source = "./storage"
}

module "nginx" {
  depends_on = [module.network]

  source = "./nginx"
}

module "network" {
  source = "./network"

  node_address = var.node_address
}

output "immich_url" {
  description = "Public URL of the Immich server"
  value       = module.immich.url
}

output "jellyfin_url" {
  description = "Public URL of the Jellyfin server"
  value       = module.jellyfin.url
}
