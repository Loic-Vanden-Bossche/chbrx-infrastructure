output "public_url" {
  description = "Public URL of the Paperless-ngx document management"
  value       = "https://${var.hostname}"
}

output "internal_url" {
  description = "Internal Kubernetes URL of Paperless-ngx"
  value       = "http://${kubernetes_service_v1.paperless.metadata[0].name}.${kubernetes_namespace_v1.paperless.metadata[0].name}.svc.cluster.local:8000"
}
