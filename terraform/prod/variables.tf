variable "cross_acc_1_aws_profile" {
  type        = string
  description = "AWS CLI profile for the prod account (use [profile prod] in ~/.aws/config)."
  default     = "prod"
}

variable "cross_acc_1_aws_region" {
  type        = string
  description = "AWS region (must match shared ECR region)."
  default     = "ap-southeast-1"
}

variable "cross_acc_1_app_image_tag" {
  type        = string
  description = "Container image tag in shared ECR prod repository."
  default     = "latest"
}

variable "cross_acc_1_shared_state_path" {
  type        = string
  description = "Path to shared root terraform.tfstate (local backend). Leave empty for default relative to this root."
  default     = ""
}

variable "cross_acc_1_shared_aws_profile" {
  type        = string
  description = "AWS CLI profile for the shared account Route 53 hosted zone."
  default     = "shared"
}

variable "cross_acc_1_root_domain" {
  type        = string
  description = "Root DNS domain managed in Route 53."
  default     = "casey.click"
}

variable "cross_acc_1_subdomain" {
  type        = string
  description = "Environment subdomain prefix."
  default     = "prod"
}
