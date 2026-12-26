terraform {
  required_version = ">= 1.15.8"
  required_providers {
    kubernetes = { source = "hashicorp/kubernetes", version = "3.6.0" }
    scaleway   = { source = "scaleway/scaleway", version = "2.96.0" }
    tls        = { source = "hashicorp/tls", version = "4.4.2" }
  }
  backend "s3" {
    bucket                      = "chbrx-terraformstate"
    key                         = "chbrx-smtp.tfstate"
    region                      = "fr-par"
    endpoints                   = { s3 = "https://s3.fr-par.scw.cloud" }
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }
}
