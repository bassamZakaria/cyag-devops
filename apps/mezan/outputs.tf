output "cloudfront_domain" {
  description = "Domain name of the CloudFront distribution; the target of the apex and wildcard alias records."
  value       = module.web.distribution_domain_name
}

output "hosted_zone_name_servers" {
  description = "Nameservers to enter at the registrar for the domain."
  value       = module.dns.name_servers
}

output "ecr_repository_url" {
  description = "Repository the deploy workflow pushes the application image to."
  value       = module.app.ecr_repository_url
}

output "web_bucket" {
  description = "Bucket the built web client is synced into."
  value       = module.web.bucket
}

output "backup_bucket" {
  description = "Bucket the sidecar syncs /data/backups into."
  value       = aws_s3_bucket.backup.id
}

output "cluster_name" {
  description = "ECS cluster running the application task."
  value       = module.app.cluster_name
}

output "service_name" {
  description = "ECS service running the application task."
  value       = module.app.service_name
}

output "api_endpoint" {
  description = "Endpoint of the HTTP API behind the CloudFront /api/* behaviour."
  value       = module.api.api_endpoint
}

output "cloudfront_distribution_id" {
  description = "Distribution the deploy workflow invalidates after a web sync."
  value       = module.web.distribution_id
}

output "deploy_role_arn" {
  description = "Role ARN for the AWS_DEPLOY_ROLE_ARN secret of the cyag-devops repository, which runs terraform apply."
  value       = module.github_oidc.deploy_role_arn
}

output "app_ci_role_arn" {
  description = "Role ARN for the AWS_DEPLOY_ROLE_ARN secret of the mezan-erp repository, which pushes the image and publishes the client."
  value       = module.github_oidc.app_ci_role_arn
}

output "oidc_provider_arn" {
  description = "The account's GitHub OIDC provider; pass it to every Cyag app added after Mezan."
  value       = module.github_oidc.oidc_provider_arn
}

output "image_tag" {
  description = "Image tag the running task definition was applied with; the deploy workflow reads it back to re-apply without changing the image."
  value       = var.image_tag
}
