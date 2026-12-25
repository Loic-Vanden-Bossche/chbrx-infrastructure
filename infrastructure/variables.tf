variable "paperless_version" {
  description = "Pinned stable Paperless-ngx image tag"
  type        = string
  default     = "3.3.4"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.paperless_version))
    error_message = "The Paperless version must be a stable release such as 3.3.4."
  }
}

variable "paperless_valkey_version" {
  description = "Pinned Valkey broker image tag for Paperless"
  type        = string
  default     = "9.1.3-alpine"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+-alpine$", var.paperless_valkey_version))
    error_message = "The Paperless Valkey tag must be a release such as 9.1.3-alpine."
  }
}

variable "paperless_hostname" {
  description = "Public DNS hostname for Paperless-ngx"
  type        = string
  default     = "paperless.chbrx.com"

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$", var.paperless_hostname))
    error_message = "The Paperless hostname must be a valid lowercase DNS hostname."
  }
}

variable "paperless_data_host_path" {
  description = "Protected host directory for Paperless documents, database, signing key and broker data"
  type        = string
  default     = "/mnt/HDD3/paperless"

  validation {
    condition     = startswith(var.paperless_data_host_path, "/mnt/") && !strcontains(var.paperless_data_host_path, "..")
    error_message = "The Paperless data path must be below /mnt/ without parent traversal."
  }
}

variable "paperless_node_hostname" {
  description = "kubernetes.io/hostname label of the node holding Paperless data"
  type        = string
  default     = "serveur-loic"

  validation {
    condition     = length(trimspace(var.paperless_node_hostname)) > 0
    error_message = "The Paperless node hostname must not be empty."
  }
}

variable "home_assistant_version" {
  description = "Pinned stable Home Assistant Container release"
  type        = string
  default     = "2026.10.2"

  validation {
    condition     = can(regex("^[0-9]{4}\\.[0-9]+\\.[0-9]+$", var.home_assistant_version))
    error_message = "The Home Assistant version must be a stable release such as 2026.10.2."
  }
}

variable "home_assistant_hostname" {
  description = "Public DNS hostname of Home Assistant"
  type        = string
  default     = "homeassistant.chbrx.com"

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$", var.home_assistant_hostname))
    error_message = "The Home Assistant hostname must be a valid lowercase DNS hostname."
  }
}

variable "home_assistant_data_host_path" {
  description = "Protected host directory for Home Assistant configuration, database and backups"
  type        = string
  default     = "/mnt/HDD3/home-assistant/config"

  validation {
    condition     = startswith(var.home_assistant_data_host_path, "/mnt/") && !strcontains(var.home_assistant_data_host_path, "..")
    error_message = "The Home Assistant data path must be below /mnt/ without parent traversal."
  }
}

variable "home_assistant_node_hostname" {
  description = "kubernetes.io/hostname label of the node holding Home Assistant data and LAN access"
  type        = string
  default     = "serveur-loic"

  validation {
    condition     = length(trimspace(var.home_assistant_node_hostname)) > 0
    error_message = "The Home Assistant node hostname must not be empty."
  }
}

variable "home_assistant_trusted_proxies" {
  description = "Proxy IPs/CIDRs for first-start HTTP configuration; later changes belong in the Home Assistant UI"
  type        = list(string)
  default     = ["10.0.0.0/16", "192.168.8.58/32"]

  validation {
    condition     = length(var.home_assistant_trusted_proxies) > 0 && alltrue([for proxy in var.home_assistant_trusted_proxies : can(cidrhost(proxy, 0)) && !endswith(proxy, "/0")])
    error_message = "Provide non-empty trusted proxy CIDRs (use /32 for a single IPv4 address); /0 is not allowed."
  }
}

variable "n8n_version" {
  description = "Pinned stable n8n image release"
  type        = string
  default     = "2.43.8"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.n8n_version))
    error_message = "The n8n version must be a stable release such as 2.43.8."
  }
}

variable "n8n_hostname" {
  description = "Public DNS hostname for the n8n editor and webhooks"
  type        = string
  default     = "n8n.chbrx.com"

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$", var.n8n_hostname))
    error_message = "The n8n hostname must be a valid lowercase DNS hostname."
  }
}

variable "n8n_data_host_path" {
  description = "Protected host path for the n8n SQLite database, encryption key and application data"
  type        = string
  default     = "/mnt/HDD3/n8n/data"

  validation {
    condition     = startswith(var.n8n_data_host_path, "/mnt/") && !strcontains(var.n8n_data_host_path, "..")
    error_message = "The n8n data path must be an absolute path below /mnt/ without parent traversal."
  }
}

variable "n8n_node_hostname" {
  description = "kubernetes.io/hostname label of the node holding the n8n data"
  type        = string
  default     = "serveur-loic"

  validation {
    condition     = length(trimspace(var.n8n_node_hostname)) > 0
    error_message = "The n8n node hostname must not be empty."
  }
}

variable "n8n_proxy_hops" {
  description = "Number of reverse proxies before n8n (1 for ingress only, 2 with an additional proxy such as Cloudflare)"
  type        = number
  default     = 1

  validation {
    condition     = var.n8n_proxy_hops >= 1 && floor(var.n8n_proxy_hops) == var.n8n_proxy_hops
    error_message = "The n8n proxy hop count must be a positive integer."
  }
}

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
  description = "Versioned ARC runner image shared by the runner and Docker-in-Docker initializer"
  type        = string
  default     = "ghcr.io/actions/actions-runner:2.339.1"

  validation {
    condition     = can(regex("^ghcr[.]io/actions/actions-runner:([0-9]+[.][0-9]+[.][0-9]+)(@sha256:[0-9a-f]{64})?$", var.runner_image))
    error_message = "Use an explicit ghcr.io/actions/actions-runner version compatible with ARC."
  }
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
  default     = "v3.4.1"

  validation {
    condition     = can(regex("^v[0-9]+\\.[0-9]+\\.[0-9]+$", var.immich_version))
    error_message = "The Immich version must be a release tag such as v3.0.3."
  }
}
