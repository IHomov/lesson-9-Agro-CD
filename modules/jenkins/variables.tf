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

variable "enable_irsa" {
  description = "Whether to create an IAM role (IRSA) for Jenkins service account to push to ECR"
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "ARN of the EKS OIDC provider"
  type        = string
  default     = ""
}

variable "oidc_provider_url" {
  description = "EKS OIDC issuer URL without https://"
  type        = string
  default     = ""
}

variable "git_repo_url" {
  description = "Git repository URL containing Jenkinsfile and Helm chart"
  type        = string
  default     = "https://github.com/IHomov/lesson-9-Agro-CD.git"
}

variable "git_branch" {
  description = "Git branch to build and update"
  type        = string
  default     = "lesson-8-9"
}

variable "git_credentials_id" {
  description = "Jenkins credentials ID for GitHub PAT"
  type        = string
  default     = "github-pat"
}

variable "github_token" {
  description = "GitHub Personal Access Token for Jenkins pipeline"
  type        = string
  default     = ""
  sensitive   = true
}

