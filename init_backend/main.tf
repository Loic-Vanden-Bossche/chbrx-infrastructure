terraform {
  required_version = ">= 1.15.8"

  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = "~> 2.79.0"
    }
  }

  backend "local" {
    path = ".terraform.tfstate"
  }
}

resource "scaleway_object_bucket" "tfstate_bucket" {
  name = "chbrx-terraformstate"
  tags = {
    key = "chbrx.tfstate"
  }
}

provider "scaleway" {
  access_key = var.access_key_id
  secret_key = var.secret_key
  project_id = var.project_id
}
