data "aws_availability_zones" "aws-azs" {}

locals {
  az_name_list = slice(data.aws_availability_zones.aws-azs.names, 0, 1)
}

# VPC_PEERING - DEV State
data "terraform_remote_state" "dev" {
  backend = "s3"
  config = {
    region = var.aws_account.region
    bucket = var.tfstate_bucket_name
    key    = "environments/dev/terraform.tfstate"
  }
}
