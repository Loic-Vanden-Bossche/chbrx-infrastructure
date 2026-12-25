variable "image_version" {
  description = "Pinned stable n8n image release"
  type        = string
}

variable "hostname" {
  description = "Public DNS hostname for n8n"
  type        = string
}

variable "data_host_path" {
  description = "Absolute path on the selected Kubernetes node for persistent n8n data"
  type        = string
}

variable "node_hostname" {
  description = "kubernetes.io/hostname label of the node holding the n8n data"
  type        = string
}

variable "proxy_hops" {
  description = "Number of trusted reverse proxies before n8n"
  type        = number
}

variable "nginx_ingress_class" {
  description = "Ingress class used to expose n8n"
  type        = string
}

variable "certificate_issuer_name" {
  description = "cert-manager ClusterIssuer used for the n8n certificate"
  type        = string
}
