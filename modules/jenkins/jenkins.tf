resource "helm_release" "jenkins" {
  name             = var.release_name
  repository       = "https://charts.jenkins.io"
  chart            = "jenkins"
  version          = var.chart_version != "" ? var.chart_version : null
  namespace        = kubernetes_namespace.jenkins.metadata[0].name
  create_namespace = false
  timeout          = 600

  values = concat(
    [file("${path.module}/values.yaml")],
    [
      yamlencode({
        controller = merge(
          {
            serviceAccount = {
              name = var.service_account_name
            }
          },
          var.admin_password != "" ? {
            admin = {
              username = "admin"
              password = var.admin_password
            }
          } : {}
        )
        agent = {
          podTemplates = {
            "kaniko-git" = {
              serviceAccount = var.service_account_name
            }
          }
        }
      })
    ]
  )

  depends_on = [
    kubernetes_namespace.jenkins
  ]
}

resource "kubernetes_namespace" "jenkins" {
  metadata {
    name = var.namespace
  }
}