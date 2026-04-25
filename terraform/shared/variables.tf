# Names use cross_acc_1_ — Terraform-safe form of the cross-acc-1- prefix (FEATURE.md).
variable "cross_acc_1_aws_profile" {
  type        = string
  description = "AWS CLI profile for the shared account (use [profile shared] in ~/.aws/config)."
  default     = "shared"
}

variable "cross_acc_1_aws_region" {
  type        = string
  description = "AWS region."
  default     = "ap-southeast-1"
}

variable "cross_acc_1_dev_task_execution_role_arn" {
  type        = string
  description = "After terraform apply in dev, set this to output task_execution_role_arn and re-apply shared."
  default     = ""
}

variable "cross_acc_1_prod_task_execution_role_arn" {
  type        = string
  description = "After terraform apply in prod, set this to output task_execution_role_arn and re-apply shared."
  default     = ""
}
