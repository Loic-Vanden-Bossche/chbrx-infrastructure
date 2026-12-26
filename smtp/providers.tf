provider "kubernetes" {
  config_path    = pathexpand(var.kubeconfig_path)
  config_context = var.kubeconfig_context
}

provider "scaleway" {
  project_id = var.project_id
  region     = "fr-par"
}

variable "kubeconfig_path" {
  type        = string
  description = "Path to the operator's CHBRX kubeconfig."
  default     = "~/.kube/config"
}

variable "kubeconfig_context" {
  type        = string
  description = "Explicit CHBRX Kubernetes context."
}

variable "project_id" {
  type        = string
  description = "Dedicated Scaleway project for the four TEM domains."
}

variable "accept_tem_terms" {
  type        = bool
  description = "Confirm the operator has accepted the Scaleway TEM terms."
  validation {
    condition     = var.accept_tem_terms
    error_message = "Review and accept the TEM terms before provisioning domains."
  }
}

variable "publish_clients" {
  type        = bool
  description = "After DNS setup, verify the domains and publish client configuration to the four existing namespaces."
  default     = false
}

variable "credential_revision" {
  description = "Increase to rotate the relay SMTP key and roll Postfix."
  type        = number
  default     = 1
  validation {
    condition     = var.credential_revision >= 1 && floor(var.credential_revision) == var.credential_revision
    error_message = "Use a positive integer."
  }
}
