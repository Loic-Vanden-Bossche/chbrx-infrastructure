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
  hostname                = var.jellyfin_hostname
  puid                    = var.jellyfin_puid
  pgid                    = var.jellyfin_pgid
  home_defaults_api_key   = var.jellyfin_home_defaults_api_key
  enhanced_version        = var.jellyfin_enhanced_version
  enhanced_checksum       = var.jellyfin_enhanced_checksum
  file_transform_version  = var.jellyfin_file_transformation_version
  file_transform_checksum = var.jellyfin_file_transformation_checksum
  tweaks_version          = var.jellyfin_tweaks_version
  tweaks_checksum         = var.jellyfin_tweaks_checksum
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

module "wizarr" {
  depends_on = [
    module.storage,
    module.nginx,
    module.cert_manager
  ]

  source = "./wizarr"

  image_version           = var.wizarr_version
  hostname                = var.wizarr_hostname
  pvc_size                = var.wizarr_pvc_size
  storage_class_name      = var.wizarr_storage_class_name
  puid                    = var.wizarr_puid
  pgid                    = var.wizarr_pgid
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

output "wizarr_url" {
  description = "Public URL of the Wizarr invitation service"
  value       = module.wizarr.public_url
}

output "wizarr_internal_url" {
  description = "Internal Kubernetes URL of the Wizarr service"
  value       = module.wizarr.internal_url
}

module "radarr" {
  depends_on = [
    module.storage,
    module.nginx,
    module.cert_manager
  ]

  source = "./radarr"

  image_version           = var.radarr_version
  hostname                = var.radarr_hostname
  ingress_enabled         = var.radarr_ingress_enabled
  config_host_path        = var.radarr_config_host_path
  media_host_path         = var.radarr_media_host_path
  downloads_host_path     = var.radarr_downloads_host_path
  puid                    = var.radarr_puid
  pgid                    = var.radarr_pgid
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

module "seerr" {
  depends_on = [
    module.storage,
    module.nginx,
    module.cert_manager,
    module.jellyfin,
    module.radarr
  ]

  source = "./seerr"

  image_version           = var.seerr_version
  hostname                = var.seerr_hostname
  config_host_path        = var.seerr_config_host_path
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

output "radarr_url" {
  description = "Public URL of the Radarr administration interface"
  value       = module.radarr.public_url
}

output "radarr_internal_url" {
  description = "Internal Kubernetes URL of Radarr"
  value       = module.radarr.internal_url
}

output "seerr_url" {
  description = "Public URL of the Seerr request interface"
  value       = module.seerr.public_url
}

output "seerr_internal_url" {
  description = "Internal Kubernetes URL of Seerr"
  value       = module.seerr.internal_url
}

module "prowlarr" {
  depends_on = [
    module.storage,
    module.nginx,
    module.cert_manager,
    module.radarr
  ]

  source = "./prowlarr"

  image_version           = var.prowlarr_version
  hostname                = var.prowlarr_hostname
  ingress_enabled         = var.prowlarr_ingress_enabled
  config_host_path        = var.prowlarr_config_host_path
  puid                    = var.prowlarr_puid
  pgid                    = var.prowlarr_pgid
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

module "sabnzbd" {
  depends_on = [
    module.storage,
    module.nginx,
    module.cert_manager
  ]

  source = "./sabnzbd"

  image_version           = var.sabnzbd_version
  hostname                = var.sabnzbd_hostname
  ingress_enabled         = var.sabnzbd_ingress_enabled
  config_host_path        = var.sabnzbd_config_host_path
  downloads_host_path     = var.radarr_downloads_host_path
  puid                    = var.sabnzbd_puid
  pgid                    = var.sabnzbd_pgid
  nginx_ingress_class     = module.nginx.ingress_class
  certificate_issuer_name = module.cert_manager.issuer_name
}

output "prowlarr_url" {
  description = "Public URL of Prowlarr when its ingress is enabled"
  value       = module.prowlarr.public_url
}

output "prowlarr_internal_url" {
  description = "Internal Kubernetes URL of Prowlarr"
  value       = module.prowlarr.internal_url
}

output "sabnzbd_url" {
  description = "Public URL of SABnzbd when its ingress is enabled"
  value       = module.sabnzbd.public_url
}

output "sabnzbd_internal_url" {
  description = "Internal Kubernetes URL of SABnzbd"
  value       = module.sabnzbd.internal_url
}
