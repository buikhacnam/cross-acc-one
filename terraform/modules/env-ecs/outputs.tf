output "alb_dns_name" {
  value       = aws_lb.main.dns_name
  description = "Public ALB DNS name that backs the custom domain."
}

output "alb_zone_id" {
  value       = aws_lb.main.zone_id
  description = "Canonical hosted zone ID of the ALB for Route 53 alias records."
}

output "ecs_cluster_name" {
  value       = aws_ecs_cluster.main.name
  description = "ECS cluster name."
}

output "ecs_service_name" {
  value       = aws_ecs_service.app.name
  description = "ECS service name."
}

output "task_execution_role_arn" {
  value       = aws_iam_role.ecs_execution.arn
  description = "Task execution role ARN (use in shared ECR repository policy)."
}

output "task_role_arn" {
  value       = aws_iam_role.ecs_task.arn
  description = "Application task role ARN (contrast with execution role)."
}
