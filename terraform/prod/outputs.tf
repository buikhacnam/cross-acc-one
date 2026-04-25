output "alb_dns_name" {
  value       = module.env_ecs.alb_dns_name
  description = "ALB DNS name behind prod.casey.click."
}

output "app_domain_name" {
  value       = "${var.cross_acc_1_subdomain}.${var.cross_acc_1_root_domain}"
  description = "Public custom domain for the prod environment."
}

output "task_execution_role_arn" {
  value       = module.env_ecs.task_execution_role_arn
  description = "Set shared variable cross_acc_1_prod_task_execution_role_arn to this value, then terraform apply in terraform/shared."
}

output "task_role_arn" {
  value       = module.env_ecs.task_role_arn
  description = "Application task role (contrast with execution role)."
}

output "ecs_cluster_name" {
  value = module.env_ecs.ecs_cluster_name
}

output "ecs_service_name" {
  value = module.env_ecs.ecs_service_name
}
