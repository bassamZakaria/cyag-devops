module "api" {
  source = "../../modules/http-api"

  name                  = local.name
  subnet_ids            = module.network.public_subnet_ids
  security_group_ids    = [module.network.vpc_link_security_group_id]
  cloud_map_service_arn = module.app.cloud_map_service_arn
  log_retention_days    = var.log_retention_days
}
