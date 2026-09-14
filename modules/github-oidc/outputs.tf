output "oidc_provider_arn" {
  description = "The OIDC provider both roles trust; pass it to every later app as provider_arn."
  value       = local.provider_arn
}

output "deploy_role_arn" {
  description = "Role the infrastructure repository's workflow assumes to run terraform apply."
  value       = aws_iam_role.deploy.arn
}

output "app_ci_role_arn" {
  description = "Role the application repository's workflow assumes to push the image and publish the client."
  value       = try(aws_iam_role.app_ci[0].arn, null)
}
