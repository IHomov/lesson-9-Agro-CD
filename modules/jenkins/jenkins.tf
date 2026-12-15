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
        controller = {
          serviceAccount = {
            create = true
            name   = var.service_account_name
            annotations = length(aws_iam_role.jenkins_ecr) > 0 ? {
              "eks.amazonaws.com/role-arn" = aws_iam_role.jenkins_ecr[0].arn
            } : {}
          }
          JCasC = {
            enabled = true
            configScripts = {
              "01-credentials" = yamlencode({
                credentials = {
                  system = {
                    domainCredentials = [
                      {
                        credentials = var.github_token != "" ? [
                          {
                            stringCredentials = {
                              scope       = "GLOBAL"
                              id          = var.git_credentials_id
                              description = "GitHub PAT for pushing image tag updates"
                              secret      = var.github_token
                            }
                          }
                        ] : []
                      }
                    ]
                  }
                }
              })
              "02-jobs" = yamlencode({
                jobs = [
                  <<-EOT
                  pipelineJob('django-app') {
                    description('Build Django image via Kaniko, push to ECR, and update image.tag in Helm values.yaml')
                    definition {
                      cpsScm {
                        scm {
                          git {
                            remote {
                              url('${var.git_repo_url}')
                              credentialsId('${var.git_credentials_id}')
                            }
                            branch('*/${var.git_branch}')
                          }
                        }
                        scriptPath('Jenkinsfile')
                      }
                    }
                  }
                  EOT
                ]
              })
            }
          }
        }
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