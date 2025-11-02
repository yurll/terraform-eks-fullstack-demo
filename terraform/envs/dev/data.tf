data "aws_availability_zones" "aws-azs" {}

data "aws_ecrpublic_authorization_token" "token" {
  region = "us-east-1"
}

locals {
  az_name_list          = slice(data.aws_availability_zones.aws-azs.names, 0, 3)
  public_subnet_cidrs   = [for k, v in local.az_name_list : cidrsubnet(var.vpc_cidr, 6, k)]
  private_subnet_cidrs  = [for k, v in local.az_name_list : cidrsubnet(var.vpc_cidr, 6, k + 3)]
  database_subnet_cidrs = [for k, v in local.az_name_list : cidrsubnet(var.vpc_cidr, 6, k + 6)]
}

# MGMT State
data "terraform_remote_state" "mgmt" {
  backend = "s3"
  config = {
    region = var.aws_account.region
    bucket = var.tfstate_bucket_name
    key    = "environments/mgmt/terraform.tfstate"
  }
}
