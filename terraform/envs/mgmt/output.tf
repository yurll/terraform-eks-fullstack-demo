### Route53 Outputs
output "zone_ns" {
  value = var.env_tags.Environment == "prod" ? null : module.zone[0].name_servers
}

### Bastion Outputs
output "openvpn_get_config_command" {
  description = "Command to retrieve OpenVPN client configuration file from S3"
  value       = "aws s3 cp s3://${module.ec2_bastion.openvpn_s3_bucket_name}/openvpn-config/client.ovpn ."
}

### Network Outputs
output "vpc_id" {
  value = module.vpc.vpc_id
}
