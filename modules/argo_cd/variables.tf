variable "namespace" {
  description = "Kubernetes namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "release_name" {
  description = "Helm release name for Argo CD"
  type        = string
  default     = "argocd"
}

variable "chart_version" {
  description = "Argo CD Helm chart version (leave empty for latest)"
  type        = string
  default     = ""
}

variable "repo_url" {
  description = "GitOps repository URL"
  type        = string
  default     = "https://github.com/IHomov/lesson-9-Agro-CD.git"
}

variable "target_revision" {
  description = "Git branch or tag to track"
  type        = string
  default     = "lesson-8-9"
}

variable "chart_path" {
  description = "Path to Helm chart inside the GitOps repository"
  type        = string
  default     = "charts/django-app"
}

variable "app_name" {
  description = "Argo CD Application name"
  type        = string
  default     = "django-app"
}

variable "dest_namespace" {
  description = "Target Kubernetes namespace for the Django application"
  type        = string
  default     = "default"
}

variable "git_username" {
  description = "Optional Git username for private repo access"
  type        = string
  default     = ""
}

variable "git_token" {
  description = "Optional Git token (PAT) for private repo access"
  type        = string
  default     = ""
  sensitive   = true
}