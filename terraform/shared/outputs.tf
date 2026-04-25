output "ecr_dev_repository_arn" {
  value       = module.shared_ecr.ecr_dev_repository_arn
  description = "Dev ECR repository ARN (for dev execution role identity policy Resource)."
}

output "ecr_prod_repository_arn" {
  value       = module.shared_ecr.ecr_prod_repository_arn
  description = "Prod ECR repository ARN."
}

output "ecr_dev_repository_url" {
  value       = module.shared_ecr.ecr_dev_repository_url
  description = "Dev image URL without tag."
}

output "ecr_prod_repository_url" {
  value       = module.shared_ecr.ecr_prod_repository_url
  description = "Prod image URL without tag."
}

output "cross_acc_1_shared_account_id" {
  value       = module.shared_ecr.cross_acc_1_shared_account_id
  description = "Shared AWS account ID."
}

output "route53_zone_id" {
  value       = aws_route53_zone.casey_click.zone_id
  description = "Public Route 53 hosted zone ID for casey.click."
}

output "route53_zone_name" {
  value       = aws_route53_zone.casey_click.name
  description = "Public Route 53 hosted zone name."
}

output "route53_zone_name_servers" {
  value       = aws_route53_zone.casey_click.name_servers
  description = "Name servers to configure at the external registrar."
}
