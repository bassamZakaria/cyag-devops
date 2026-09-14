output "vpc_id" {
  description = "The VPC every other module attaches to."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "The two public subnets the task, the mount targets and the VPC link sit in."
  value       = aws_subnet.public[*].id
}

output "app_security_group_id" {
  description = "Security group of the application task."
  value       = aws_security_group.app.id
}

output "vpc_link_security_group_id" {
  description = "Security group of the API Gateway VPC link."
  value       = aws_security_group.vpc_link.id
}

output "efs_security_group_id" {
  description = "Security group of the EFS mount targets."
  value       = aws_security_group.efs.id
}
