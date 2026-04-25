provider "aws" {
  region  = var.cross_acc_1_aws_region
  profile = var.cross_acc_1_aws_profile
}

provider "aws" {
  alias   = "shared"
  region  = var.cross_acc_1_aws_region
  profile = var.cross_acc_1_shared_aws_profile
}

locals {
  shared_state_path = trimspace(var.cross_acc_1_shared_state_path) != "" ? var.cross_acc_1_shared_state_path : "${path.root}/../shared/terraform.tfstate"
  domain_name       = "${var.cross_acc_1_subdomain}.${var.cross_acc_1_root_domain}"
}

data "terraform_remote_state" "shared" {
  backend = "local"
  config = {
    path = local.shared_state_path
  }
}

resource "aws_acm_certificate" "app" {
  domain_name       = local.domain_name
  validation_method = "DNS"

  tags = {
    Name = "cross-acc-1-prod-cert"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "certificate_validation" {
  for_each = {
    for dvo in aws_acm_certificate.app.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  provider = aws.shared

  zone_id = data.terraform_remote_state.shared.outputs.route53_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
}

resource "aws_acm_certificate_validation" "app" {
  certificate_arn         = aws_acm_certificate.app.arn
  validation_record_fqdns = [for record in aws_route53_record.certificate_validation : record.fqdn]
}

module "env_ecs" {
  source = "../modules/env-ecs"

  cross_acc_1_environment               = "prod"
  cross_acc_1_aws_region                = var.cross_acc_1_aws_region
  cross_acc_1_shared_ecr_repository_arn = data.terraform_remote_state.shared.outputs.ecr_prod_repository_arn
  cross_acc_1_container_image           = "${data.terraform_remote_state.shared.outputs.ecr_prod_repository_url}:${var.cross_acc_1_app_image_tag}"
  cross_acc_1_container_port            = 3000
  cross_acc_1_domain_name               = local.domain_name
  cross_acc_1_acm_certificate_arn       = aws_acm_certificate_validation.app.certificate_arn
}

resource "aws_route53_record" "app" {
  provider = aws.shared

  zone_id = data.terraform_remote_state.shared.outputs.route53_zone_id
  name    = local.domain_name
  type    = "A"

  alias {
    name                   = module.env_ecs.alb_dns_name
    zone_id                = module.env_ecs.alb_zone_id
    evaluate_target_health = true
  }
}
