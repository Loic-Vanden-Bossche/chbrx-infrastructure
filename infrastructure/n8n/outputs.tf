output "public_url" {
  description = "Public URL of the n8n editor and webhooks"
  value       = "https://${var.hostname}"
}

output "internal_url" {
  description = "Internal Kubernetes URL of n8n"
  value       = "http://${kubernetes_service_v1.n8n.metadata[0].name}.${kubernetes_namespace_v1.n8n.metadata[0].name}.svc.cluster.local:5678"
}
