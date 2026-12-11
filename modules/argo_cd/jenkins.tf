resource "kubernetes_namespace" "argocd" {
  metadata {
    name = var.namespace
  }
}

resource "helm_release" "argocd" {
  name             = var.release_name
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.chart_version != "" ? var.chart_version : null
  namespace        = kubernetes_namespace.argocd.metadata[0].name
  create_namespace = false
  timeout          = 600

  values = [
    file("${path.module}/values.yaml")
  ]

  depends_on = [
    kubernetes_namespace.argocd
  ]
}

resource "helm_release" "django_app_argocd" {
  name             = "${var.app_name}-argocd"
  chart            = "${path.module}/charts"
  namespace        = kubernetes_namespace.argocd.metadata[0].name
  create_namespace = false

  values = [
    yamlencode({
      repo = {
        url            = var.repo_url
        targetRevision = var.target_revision
        path           = var.chart_path
        username       = var.git_username
        token          = var.git_token
      }
      app = {
        name          = var.app_name
        destNamespace = var.dest_namespace
      }
    })
  ]

  depends_on = [
    helm_release.argocd
  ]
}