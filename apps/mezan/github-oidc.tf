module "github_oidc" {
  source = "../../modules/github-oidc"

  name = local.name

  # Mezan is the first Cyag app, so it owns the account's single OIDC provider.
  # Every app added later passes provider_arn = this module's oidc_provider_arn
  # with create_provider left false.
  create_provider = var.create_oidc_provider
  provider_arn    = var.oidc_provider_arn

  deploy_repository = var.deploy_repository
  app_ci_repository = var.app_ci_repository
  app_ci_branch     = var.app_ci_branch
  deploy_role_admin = var.deploy_role_admin

  region           = local.region
  state_bucket     = var.state_bucket
  state_lock_table = var.state_lock_table

  ecr_repository_arn          = module.app.ecr_repository_arn
  web_bucket_arn              = module.web.bucket_arn
  cloudfront_distribution_arn = module.web.distribution_arn
}
