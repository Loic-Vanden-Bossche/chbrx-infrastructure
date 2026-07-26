output "url" {
  description = "Public URL of the Immich server"
  value       = "https://immich.chbrx.com"
}

output "library_path" {
  description = "Protected host path containing Immich photos and videos"
  value       = "/mnt/HDD4/immich/library"
}

output "database_path" {
  description = "Protected host path containing the Immich PostgreSQL database"
  value       = "/mnt/HDD4/immich/postgres"
}
