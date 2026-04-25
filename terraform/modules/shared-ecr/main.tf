terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

locals {
  ecr_pull_actions = [
    "ecr:GetDownloadUrlForLayer",
    "ecr:BatchGetImage",
    "ecr:BatchCheckLayerAvailability",
  ]
}

resource "aws_ecr_repository" "cross_acc_1_app_dev" {
  name                 = "cross-acc-1-app-dev"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository" "cross_acc_1_app_prod" {
  name                 = "cross-acc-1-app-prod"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository_policy" "cross_acc_1_app_dev" {
  count      = trimspace(var.cross_acc_1_dev_task_execution_role_arn) != "" ? 1 : 0
  repository = aws_ecr_repository.cross_acc_1_app_dev.name

  # ECR repository policies must not include Statement.Resource; scope is implicit per repository.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CrossAccountPullDevExecutionRoleOnly"
        Effect = "Allow"
        Principal = {
          AWS = trimspace(var.cross_acc_1_dev_task_execution_role_arn)
        }
        Action = local.ecr_pull_actions
      }
    ]
  })
}

resource "aws_ecr_repository_policy" "cross_acc_1_app_prod" {
  count      = trimspace(var.cross_acc_1_prod_task_execution_role_arn) != "" ? 1 : 0
  repository = aws_ecr_repository.cross_acc_1_app_prod.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CrossAccountPullProdExecutionRoleOnly"
        Effect = "Allow"
        Principal = {
          AWS = trimspace(var.cross_acc_1_prod_task_execution_role_arn)
        }
        Action = local.ecr_pull_actions
      }
    ]
  })
}
