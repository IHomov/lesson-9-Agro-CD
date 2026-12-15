data "aws_iam_policy_document" "jenkins_ecr_assume_role" {
  count = var.enable_irsa && var.oidc_provider_arn != "" && var.oidc_provider_url != "" ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:sub"
      values   = ["system:serviceaccount:${var.namespace}:${var.service_account_name}"]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "jenkins_ecr_push" {
  count = var.enable_irsa ? 1 : 0

  statement {
    effect = "Allow"
    actions = [
      "ecr:GetAuthorizationToken"
    ]
    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeImages",
      "ecr:DescribeRepositories",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:ListImages",
      "ecr:PutImage",
      "ecr:UploadLayerPart"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role" "jenkins_ecr" {
  count = var.enable_irsa && var.oidc_provider_arn != "" && var.oidc_provider_url != "" ? 1 : 0

  name               = "${var.release_name}-${var.namespace}-ecr-role"
  assume_role_policy = data.aws_iam_policy_document.jenkins_ecr_assume_role[0].json
}

resource "aws_iam_role_policy" "jenkins_ecr_push" {
  count = var.enable_irsa && var.oidc_provider_arn != "" && var.oidc_provider_url != "" ? 1 : 0

  name   = "${var.release_name}-${var.namespace}-ecr-push"
  role   = aws_iam_role.jenkins_ecr[0].id
  policy = data.aws_iam_policy_document.jenkins_ecr_push[0].json
}