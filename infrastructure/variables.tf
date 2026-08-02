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
  description = "Stable LinuxServer Jellyfin image tag"
  type        = string
  default     = "10.11.11"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.jellyfin_version))
    error_message = "The Jellyfin version must be a release such as 10.11.11."
  }
}

variable "jellyfin_hostname" {
  description = "Public hostname used to expose Jellyfin"
  type        = string
  default     = "hollyfilms.chbrx.com"

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$", var.jellyfin_hostname))
    error_message = "The Jellyfin hostname must be a valid lowercase DNS hostname."
  }
}

variable "jellyfin_puid" {
  description = "Linux user ID used by the Jellyfin process"
  type        = number
  default     = 1000
}

variable "jellyfin_pgid" {
  description = "Linux group ID used by the Jellyfin process"
  type        = number
  default     = 1000
}

variable "jellyfin_home_defaults_api_key" {
  description = "Jellyfin API key used to apply the CHBRX home layout to new non-admin users; null or empty disables the automation"
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
}

variable "jellyfin_enhanced_version" {
  description = "Pinned Jellyfin Enhanced plugin version compatible with Jellyfin 10.11"
  type        = string
  default     = "12.0.0.0"
}

variable "jellyfin_enhanced_checksum" {
  description = "MD5 checksum published in the Jellyfin Enhanced plugin catalog"
  type        = string
  default     = "6B52D47A302C244FF6D256389A055413"
}

variable "jellyfin_file_transformation_version" {
  description = "Pinned File Transformation plugin version compatible with Jellyfin"
  type        = string
  default     = "2.5.11.0"
}

variable "jellyfin_file_transformation_checksum" {
  description = "MD5 checksum published for the Jellyfin-specific File Transformation package"
  type        = string
  default     = "31FCD58D863995C0A3047D2266D72EF6"
}

variable "jellyfin_tweaks_version" {
  description = "Pinned Jellyfin Tweaks plugin version compatible with Jellyfin 10.11"
  type        = string
  default     = "3.1.0.0"
}

variable "jellyfin_tweaks_checksum" {
  description = "MD5 checksum published in the Jellyfin 10.11 plugin catalog"
  type        = string
  default     = "0BC862688C9045D7C2793CBDA0AA8446"
}

variable "wizarr_version" {
  description = "Wizarr container image release tag"
  type        = string
  default     = "v2026.7.1"

  validation {
    condition     = can(regex("^v[0-9]{4}\\.[0-9]+\\.[0-9]+$", var.wizarr_version))
    error_message = "The Wizarr version must be a release tag such as v2026.7.1."
  }
}

variable "wizarr_hostname" {
  description = "Public hostname used to expose Wizarr"
  type        = string
  default     = "invite.hollyfilms.chbrx.com"

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$", var.wizarr_hostname))
    error_message = "The Wizarr hostname must be a valid lowercase DNS hostname."
  }
}

variable "wizarr_pvc_size" {
  description = "Persistent storage requested for Wizarr configuration and database data"
  type        = string
  default     = "2Gi"
}

variable "wizarr_storage_class_name" {
  description = "Storage class used by the Wizarr persistent volume claim"
  type        = string
  default     = "local-path"
}

variable "wizarr_puid" {
  description = "Linux user ID used by the Wizarr process"
  type        = number
  default     = 1000
}

variable "wizarr_pgid" {
  description = "Linux group ID used by the Wizarr process"
  type        = number
  default     = 1000
}

variable "radarr_version" {
  description = "Pinned LinuxServer Radarr image tag"
  type        = string
  default     = "6.3.0.10514-ls312"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+-ls[0-9]+$", var.radarr_version))
    error_message = "The Radarr version must be a LinuxServer tag such as 6.3.0.10514-ls312."
  }
}

variable "radarr_hostname" {
  description = "Public hostname used to expose Radarr"
  type        = string
  default     = "radarr.chbrx.com"
}

variable "radarr_ingress_enabled" {
  description = "Expose Radarr through the public TLS ingress after application authentication is configured"
  type        = bool
  default     = false
}

variable "radarr_config_host_path" {
  description = "Protected HDD3 host path used for Radarr configuration"
  type        = string
  default     = "/mnt/HDD3/radarr/config"
}

variable "radarr_media_host_path" {
  description = "HDD3 host path shared by Radarr and the Jellyfin media library"
  type        = string
  default     = "/mnt/HDD3/jellyfin/media"
}

variable "radarr_downloads_host_path" {
  description = "HDD3 host path reserved for the future download client"
  type        = string
  default     = "/mnt/HDD3/downloads"
}

variable "radarr_puid" {
  description = "Linux user ID used by Radarr"
  type        = number
  default     = 1000
}

variable "radarr_pgid" {
  description = "Linux group ID used by Radarr"
  type        = number
  default     = 1000
}

variable "seerr_version" {
  description = "Pinned official Seerr image release tag"
  type        = string
  default     = "v3.4.1"

  validation {
    condition     = can(regex("^v[0-9]+\\.[0-9]+\\.[0-9]+$", var.seerr_version))
    error_message = "The Seerr version must be a release tag such as v3.4.1."
  }
}

variable "seerr_hostname" {
  description = "Public hostname used to expose Seerr"
  type        = string
  default     = "seerr.chbrx.com"
}

variable "seerr_config_host_path" {
  description = "Protected HDD3 host path used for Seerr configuration"
  type        = string
  default     = "/mnt/HDD3/seerr/config"
}

variable "prowlarr_version" {
  description = "Pinned LinuxServer Prowlarr image tag"
  type        = string
  default     = "2.5.2.5491-ls155"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+-ls[0-9]+$", var.prowlarr_version))
    error_message = "The Prowlarr version must be a LinuxServer tag such as 2.5.2.5491-ls155."
  }
}

variable "prowlarr_hostname" {
  description = "Public hostname reserved for Prowlarr"
  type        = string
  default     = "prowlarr.chbrx.com"
}

variable "prowlarr_ingress_enabled" {
  description = "Expose Prowlarr through public TLS after application authentication is configured"
  type        = bool
  default     = false
}

variable "prowlarr_config_host_path" {
  description = "Protected HDD3 host path used for Prowlarr configuration"
  type        = string
  default     = "/mnt/HDD3/prowlarr/config"
}

variable "prowlarr_puid" {
  description = "Linux user ID used by Prowlarr"
  type        = number
  default     = 1000
}

variable "prowlarr_pgid" {
  description = "Linux group ID used by Prowlarr"
  type        = number
  default     = 1000
}

variable "sabnzbd_version" {
  description = "Pinned LinuxServer SABnzbd image tag"
  type        = string
  default     = "5.0.4-ls264"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+-ls[0-9]+$", var.sabnzbd_version))
    error_message = "The SABnzbd version must be a LinuxServer tag such as 5.0.4-ls264."
  }
}

variable "sabnzbd_hostname" {
  description = "Public hostname reserved for SABnzbd"
  type        = string
  default     = "sabnzbd.chbrx.com"
}

variable "sabnzbd_ingress_enabled" {
  description = "Expose SABnzbd through public TLS after application authentication is configured"
  type        = bool
  default     = false
}

variable "sabnzbd_config_host_path" {
  description = "Protected HDD3 host path used for SABnzbd configuration"
  type        = string
  default     = "/mnt/HDD3/sabnzbd/config"
}

variable "sabnzbd_puid" {
  description = "Linux user ID used by SABnzbd"
  type        = number
  default     = 1000
}

variable "sabnzbd_pgid" {
  description = "Linux group ID used by SABnzbd"
  type        = number
  default     = 1000
}
