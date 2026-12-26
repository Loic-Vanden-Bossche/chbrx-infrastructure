terraform {
  required_version = ">= 1.15.8"
  required_providers {
    namecheap = { source = "namecheap/namecheap", version = "2.10.4" }
  }
  backend "s3" {
    bucket                      = "chbrx-terraformstate"
    key                         = "chbrx-smtp-dns.tfstate"
    region                      = "fr-par"
    endpoints                   = { s3 = "https://s3.fr-par.scw.cloud" }
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }
}
