provider "aws" {
  region  = var.cross_acc_1_aws_region
  profile = var.cross_acc_1_aws_profile
}

resource "aws_route53_zone" "casey_click" {
  name = "casey.click"

  tags = {
    Name = "casey.click"
  }
}

module "shared_ecr" {
  source = "../modules/shared-ecr"

  cross_acc_1_dev_task_execution_role_arn  = var.cross_acc_1_dev_task_execution_role_arn
  cross_acc_1_prod_task_execution_role_arn = var.cross_acc_1_prod_task_execution_role_arn
}
