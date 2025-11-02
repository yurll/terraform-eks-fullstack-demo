### ACM Outputs
output "acm_certificate_arn" {
  description = "The ARN of the ACM certificate"
  value       = module.acm.acm_certificate_arn
}

### Route53 Outputs
output "zone_ns" {
  value = var.env_tags.Environment == "prod" ? null : module.zone[0].name_servers
}
output "domain_name" {
  value = module.zone[0].name
}

### Network Outputs
output "vpc_id" {
  value = module.vpc.vpc_id
}

### RDS Outputs
output "rds_endpoint" {
  description = "Writer endpoint for the cluster"
  value       = module.aurora.cluster_endpoint
}

output "rds_reader_endpoint" {
  description = "A read-only endpoint for the cluster, automatically load-balanced across replicas"
  value       = module.aurora.cluster_reader_endpoint
}

output "rds_database_name" {
  description = "Name for an automatically created database on cluster creation"
  value       = module.aurora.cluster_database_name
}

output "rds_credentials_secret_arn" {
  description = "The ARN of the Secrets Manager secret created to store the database credentials"
  value       = module.aurora.cluster_master_user_secret[0].secret_arn
}

output "aws_iam_role_alb_controller_arn" {
  description = "The ARN of the IAM Role for the ALB Controller"
  value       = aws_iam_role.alb_controller.arn
}

output "eks_cluster_name" {
  description = "The name of the EKS Cluster"
  value       = module.eks.cluster_name
}
