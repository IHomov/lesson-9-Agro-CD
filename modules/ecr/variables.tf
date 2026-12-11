variable "repository_name" {
  description = "Name of the ECR repository"
  type        = string
  default     = "django-app"
}

variable "image_tag_mutability" {
  description = "Tag mutability setting for ECR repository"
  type        = string
  default     = "MUTABLE"
}

variable "scan_on_push" {
  description = "Scan images on push"
  type        = bool
  default     = true
}