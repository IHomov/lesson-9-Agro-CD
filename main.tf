terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.25"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

data "aws_eks_cluster_auth" "main" {
  name = module.eks.cluster_name
}

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_ca_certificate)
  token                  = data.aws_eks_cluster_auth.main.token
}

provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_ca_certificate)
    token                  = data.aws_eks_cluster_auth.main.token
  }
}

module "s3_backend" {
  source = "./modules/s3-backend"

  region              = "us-west-2"
  bucket_name         = "ihomov-tf-state-lesson-8-9-578417824941"
  dynamodb_table_name = "terraform-state-lock-lesson-8-9"
}

module "vpc" {
  source = "./modules/vpc"

  vpc_name = "lesson-8-9-vpc"
  azs      = ["us-west-2a", "us-west-2b"]
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = "django-app"
}

module "eks" {
  source = "./modules/eks"

  cluster_name       = "lesson-8-9-eks"
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  depends_on = [
    module.vpc
  ]
}

module "jenkins" {
  source = "./modules/jenkins"

  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url

  depends_on = [
    module.eks
  ]
}

module "argo_cd" {
  source = "./modules/argo_cd"

  repo_url        = "https://github.com/IHomov/lesson-9-Agro-CD.git"
  target_revision = "lesson-8-9"
  chart_path      = "charts/django-app"

  depends_on = [
    module.eks
  ]
}