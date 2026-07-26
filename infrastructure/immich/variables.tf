variable "db_password" {
  description = "Password for the Immich PostgreSQL database"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 16 && can(regex("^[A-Za-z0-9]+$", var.db_password))
    error_message = "The Immich database password must contain at least 16 alphanumeric characters."
  }
}

variable "immich_version" {
  description = "Immich release tag used by the server and machine-learning images"
  type        = string
}

variable "nginx_ingress_class" {
  description = "Ingress class for the NGINX Ingress Controller"
  type        = string
}

variable "certificate_issuer_name" {
  description = "Name of the cert-manager ClusterIssuer"
  type        = string
}
