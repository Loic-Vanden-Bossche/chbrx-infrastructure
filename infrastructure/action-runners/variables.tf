variable "repository_name" {
  description = "GitHub repository name"
  type        = string
}

variable "image" {
  description = "Docker image for the action runner"
  type        = string
}

variable "ghcr_username" {
  description = "GitHub username used to pull the runner image"
  type        = string
}

variable "ghcr_token" {
  description = "GitHub token used to pull the runner image"
  type        = string
  sensitive   = true
}

variable "github_pat" {
  description = "GitHub Personal Access Token"
  type        = string
  sensitive   = true
}
