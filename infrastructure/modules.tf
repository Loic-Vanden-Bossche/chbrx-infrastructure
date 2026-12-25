module "paperless" {
  source = "./paperless"

  image_version           = var.paperless_version
  valkey_version          = var.paperless_valkey_version
  hostname                = var.paperless_hostname
  data_host_path          = var.paperless_data_host_path
  node_hostname           = var.paperless_node_hostname
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

output "paperless_url" {
  description = "Public URL of Paperless-ngx"
  value       = module.paperless.public_url
}

output "paperless_internal_url" {
  description = "Internal Kubernetes URL of Paperless-ngx"
  value       = module.paperless.internal_url
}

module "home_assistant" {
  source = "./home_assistant"

  image_version           = var.home_assistant_version
  hostname                = var.home_assistant_hostname
  data_host_path          = var.home_assistant_data_host_path
  node_hostname           = var.home_assistant_node_hostname
  trusted_proxies         = var.home_assistant_trusted_proxies
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

output "home_assistant_url" {
  description = "Public URL of Home Assistant"
  value       = module.home_assistant.public_url
}

output "home_assistant_internal_url" {
  description = "Internal Kubernetes URL of Home Assistant"
  value       = module.home_assistant.internal_url
}

module "n8n" {
  source = "./n8n"

  image_version           = var.n8n_version
  hostname                = var.n8n_hostname
  data_host_path          = var.n8n_data_host_path
  node_hostname           = var.n8n_node_hostname
  proxy_hops              = var.n8n_proxy_hops
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

output "n8n_url" {
  description = "Public URL of the n8n editor and webhooks"
  value       = module.n8n.public_url
}

output "n8n_internal_url" {
  description = "Internal Kubernetes URL of n8n"
  value       = module.n8n.internal_url
}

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
