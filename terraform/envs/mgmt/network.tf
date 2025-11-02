module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "mgmt-vpc"
  cidr = var.vpc_cidr

  azs            = local.az_name_list
  public_subnets = [for k, v in local.az_name_list : cidrsubnet(var.vpc_cidr, 6, k)]
}

### VPC_PEERING
module "vpc_peering_to_dev" {
  source           = "cloudposse/vpc-peering/aws"
  stage            = var.env_tags.Environment
  name             = "mgmt-dev"
  requestor_vpc_id = module.vpc.vpc_id
  acceptor_vpc_id  = data.terraform_remote_state.dev.outputs.vpc_id
}
