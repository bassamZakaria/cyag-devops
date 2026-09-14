module "network" {
  source = "../../modules/network"

  name                           = local.name
  vpc_cidr                       = var.vpc_cidr
  app_port                       = local.app_port
  app_security_group_description = "Fargate task running the Mezan server."
  efs_security_group_description = "EFS mount targets holding the tenant databases."
}
