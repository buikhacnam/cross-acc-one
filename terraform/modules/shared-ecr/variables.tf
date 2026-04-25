# Terraform identifiers use underscores; this matches the project prefix cross-acc-1- (see FEATURE.md).
variable "cross_acc_1_dev_task_execution_role_arn" {
  type        = string
  description = "Dev account ECS task execution role ARN; empty skips dev repository policy until set."
  default     = ""
}

variable "cross_acc_1_prod_task_execution_role_arn" {
  type        = string
  description = "Prod account ECS task execution role ARN; empty skips prod repository policy until set."
  default     = ""
}
