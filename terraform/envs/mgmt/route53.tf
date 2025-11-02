module "zone" {
  count  = var.env_tags.Environment == "prod" ? 0 : 1
  source = "terraform-aws-modules/route53/aws"

  name = var.env_tags.Environment == "mgmt" ? var.domain_name : "${var.dev_domain_prefix}.${var.domain_name}"
}
