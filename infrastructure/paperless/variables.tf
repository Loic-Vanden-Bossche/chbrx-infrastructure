variable "image_version" {
  description = "Pinned stable Paperless-ngx image release"
  type        = string
}

variable "valkey_version" {
  description = "Pinned Valkey broker image tag"
  type        = string
}

variable "hostname" {
  description = "Public DNS hostname for Paperless-ngx"
  type        = string
}

variable "data_host_path" {
  description = "Node directory containing data, media, consume, export and broker subdirectories"
  type        = string
}

variable "node_hostname" {
  description = "kubernetes.io/hostname label of the node holding the documents"
  type        = string
}

variable "nginx_ingress_class" {
  description = "Ingress class used to expose Paperless-ngx"
  type        = string
}

variable "certificate_issuer_name" {
  description = "cert-manager ClusterIssuer for the Paperless certificate"
  type        = string
}
