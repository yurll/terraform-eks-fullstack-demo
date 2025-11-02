provider "aws" {
  region = var.aws_account.region
  default_tags {
    tags = merge(var.base_tags, var.env_tags)
  }
}

module "ec2_bastion" {
  source        = "git::https://github.com/yurll/terraform-aws-bastion-openvpn.git"
  image_type    = "t3.micro"
  vpc           = module.vpc.vpc_id
  public_subnet = module.vpc.public_subnets[0]
  scale_schedule = {
    enabled            = "true"
    morning_recurrence = "0 9 * * 1-5"
    night_recurrence   = "0 18 * * 1-5"
  }
  additional_cidrs = ["10.1.0.0/16", "10.2.0.0/16"]
}

output "private_key_pem" {
  description = "Private key data in PEM (RFC 1421) format"
  value       = module.ec2_bastion.private_key_pem
  sensitive   = true
}

output "bastion_security_group_id" {
  description = "Security Group ID of the Bastion Host"
  value       = module.ec2_bastion.openvpn_security_group_id
}
