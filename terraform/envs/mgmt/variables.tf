variable "aws_account" {
  description = "Map of AWS accounts and regions"
  type = object({
    account_id = string
    region     = string
  })
}

variable "tfstate_bucket_name" {
  description = "S3 bucket name for Terraform state"
  type        = string
}

variable "domain_name" {
  description = "Domain name for production"
  type        = string
  default     = "example.com"
}

variable "dev_domain_prefix" {
  description = "Prefix for dev domain"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR for VPC"
  type        = string
}

variable "subnet_mask" {
  description = "Subnet mask for VPC subnets"
  type        = number
  default     = 22
}

variable "base_tags" {
  description = "Tags for the entire project"
  type        = map(string)
  default = {
    Project   = "TerraformEKSFullstackDemo"
    ManagedBy = "Terraform"
  }
}

variable "env_tags" {
  description = "Tags for this environment"
  type        = map(string)
}
