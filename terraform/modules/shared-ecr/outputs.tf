output "ecr_dev_repository_arn" {
  value       = aws_ecr_repository.cross_acc_1_app_dev.arn
  description = "ARN of cross-acc-1-app-dev repository."
}

output "ecr_prod_repository_arn" {
  value       = aws_ecr_repository.cross_acc_1_app_prod.arn
  description = "ARN of cross-acc-1-app-prod repository."
}

output "ecr_dev_repository_url" {
  value       = aws_ecr_repository.cross_acc_1_app_dev.repository_url
  description = "Image URL prefix for dev (without tag)."
}

output "ecr_prod_repository_url" {
  value       = aws_ecr_repository.cross_acc_1_app_prod.repository_url
  description = "Image URL prefix for prod (without tag)."
}

output "cross_acc_1_shared_account_id" {
  value       = data.aws_caller_identity.current.account_id
  description = "Shared account ID."
}

data "aws_caller_identity" "current" {}
