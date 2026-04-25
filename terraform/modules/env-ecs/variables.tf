# Terraform identifiers use underscores; semantic prefix cross-acc-1- (FEATURE.md).
variable "cross_acc_1_environment" {
  type        = string
  description = "Environment label: dev or prod."
}

variable "cross_acc_1_aws_region" {
  type        = string
  description = "AWS region (e.g. ap-southeast-1)."
}

variable "cross_acc_1_shared_ecr_repository_arn" {
  type        = string
  description = "Full ARN of the ECR repository in the shared account this environment pulls from."
}

variable "cross_acc_1_container_image" {
  type        = string
  description = "Full container image URI including tag."
}

variable "cross_acc_1_container_port" {
  type        = number
  description = "Container port the app listens on."
  default     = 3000
}

variable "cross_acc_1_vpc_cidr" {
  type        = string
  description = "VPC CIDR for this environment."
  default     = "10.0.0.0/16"
}

variable "cross_acc_1_desired_task_count" {
  type        = number
  description = "ECS service desired count."
  default     = 1
}

variable "cross_acc_1_fargate_cpu" {
  type    = number
  default = 256
}

variable "cross_acc_1_fargate_memory" {
  type    = number
  default = 512
}

variable "cross_acc_1_domain_name" {
  type        = string
  description = "Public DNS name served by the ALB."
}

variable "cross_acc_1_acm_certificate_arn" {
  type        = string
  description = "ACM certificate ARN for the ALB HTTPS listener."
}
