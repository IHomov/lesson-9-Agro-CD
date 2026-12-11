variable "namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "release_name" {
  description = "Helm release name for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "chart_version" {
  description = "Jenkins Helm chart version (leave empty for latest)"
  type        = string
  default     = ""
}

variable "service_account_name" {
  description = "Kubernetes ServiceAccount name for Jenkins controller and agents"
  type        = string
  default     = "jenkins"
}

variable "admin_password" {
  description = "Initial admin password for Jenkins (if empty, chart generates one)"
  type        = string
  default     = ""
  sensitive   = true
}