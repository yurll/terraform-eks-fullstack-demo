terraform {
  backend "s3" {
    # bucket       = "demo-terraform-eks-fullstack"
    key          = "environments/mgmt/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
