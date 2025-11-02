module "acm" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 6.1"

  domain_name = "${var.dev_domain_prefix}.${var.domain_name}"
  zone_id     = module.zone[0].id

  validation_method = "DNS"

  subject_alternative_names = [
    "*.${var.dev_domain_prefix}.${var.domain_name}",
  ]

  wait_for_validation = false

  tags = {
    Name = "${var.dev_domain_prefix}.${var.domain_name}"
  }
}
