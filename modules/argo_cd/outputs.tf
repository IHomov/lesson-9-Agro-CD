output "namespace" {
  value = kubernetes_namespace.argocd.metadata[0].name
}

output "release_name" {
  value = helm_release.argocd.name
}

output "application_name" {
  value = var.app_name
}

output "argocd_admin_password_command" {
  description = "Command to retrieve the initial Argo CD admin password"
  value       = "kubectl -n ${kubernetes_namespace.argocd.metadata[0].name} get secret argocd-initial-admin-secret -o jsonpath=\"{.data.password}\" | base64 -d; echo"
}
