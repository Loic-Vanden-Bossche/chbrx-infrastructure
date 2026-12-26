terraform {
  required_providers {
    scaleway   = { source = "scaleway/scaleway" }
    kubernetes = { source = "hashicorp/kubernetes" }
    tls        = { source = "hashicorp/tls" }
  }
}

variable "project_id" { type = string }
variable "namespace" { type = string }
variable "host" { type = string }
variable "credential_revision" { type = number }

output "server_secret" { value = kubernetes_secret_v1.server.metadata[0].name }
output "upstream_secret" {
  depends_on = [scaleway_iam_policy.send]
  value      = kubernetes_secret_v1.smtp.metadata[0].name
}
output "certificate" { value = tls_locally_signed_cert.server.cert_pem }
output "ca" { value = tls_self_signed_cert.ca.cert_pem }
