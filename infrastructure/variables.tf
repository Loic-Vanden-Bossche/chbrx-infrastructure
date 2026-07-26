variable "kubeconfig_path" {
  description = "Path to the kubeconfig file"
  type        = string
  default     = "~/.kube/config"
}

variable "certificate_email" {
  description = "Email address for Let's Encrypt notifications"
  type        = string
}

variable "github_pat" {
  description = "GitHub Personal Access Token"
  type        = string
  sensitive   = true
}

variable "ghcr_username" {
  description = "GitHub username used to pull the images"
  type        = string
}

variable "ghcr_token" {
  description = "GitHub secret used to pull the images"
  type        = string
  sensitive   = true
}

variable "runner_image" {
  description = "GitHub runner image"
  type        = string
}

variable "repository_name" {
  description = "GitHub repository name"
  type        = string
}

variable "node_address" {
  description = "Node address for the Kubernetes cluster"
  type        = string
}

variable "immich_db_password" {
  description = "Password for the Immich PostgreSQL database"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.immich_db_password) >= 16 && can(regex("^[A-Za-z0-9]+$", var.immich_db_password))
    error_message = "The Immich database password must contain at least 16 alphanumeric characters."
  }
}

variable "immich_version" {
  description = "Immich release tag used by the server and machine-learning images"
  type        = string
  default     = "v3.0.3"

  validation {
    condition     = can(regex("^v[0-9]+\\.[0-9]+\\.[0-9]+$", var.immich_version))
    error_message = "The Immich version must be a release tag such as v3.0.3."
  }
}

variable "jellyfin_version" {
  description = "Jellyfin stable release used by the server image"
  type        = string
  default     = "10.11.11"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.jellyfin_version))
    error_message = "The Jellyfin version must be a release such as 10.11.11."
  }
}
