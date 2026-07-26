variable "jellyfin_version" {
  description = "Jellyfin release used by the server image"
  type        = string
}

variable "nginx_ingress_class" {
  description = "Ingress class used to expose Jellyfin"
  type        = string
}

variable "certificate_issuer_name" {
  description = "cert-manager ClusterIssuer used for the Jellyfin certificate"
  type        = string
}
