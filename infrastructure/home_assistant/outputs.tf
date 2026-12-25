output "public_url" {
  description = "Public URL of the Home Assistant interface"
  value       = "https://${var.hostname}"
}

output "internal_url" {
  description = "Internal Kubernetes URL of Home Assistant"
  value       = "http://${kubernetes_service_v1.home_assistant.metadata[0].name}.${kubernetes_namespace_v1.home_assistant.metadata[0].name}.svc.cluster.local:8123"
}
