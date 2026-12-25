variable "image_version" {
  description = "Pinned stable Home Assistant Container release"
  type        = string
}

variable "hostname" {
  description = "Public hostname for Home Assistant"
  type        = string
}

variable "data_host_path" {
  description = "Host directory mounted at /config"
  type        = string
}

variable "node_hostname" {
  description = "kubernetes.io/hostname label of the node holding the configuration"
  type        = string
}

variable "trusted_proxies" {
  description = "Proxy addresses/CIDRs used to bootstrap HTTP configuration on first startup"
  type        = list(string)
}

variable "nginx_ingress_class" {
  description = "Ingress class used to expose Home Assistant"
  type        = string
}

variable "certificate_issuer_name" {
  description = "cert-manager ClusterIssuer for the public certificate"
  type        = string
}
