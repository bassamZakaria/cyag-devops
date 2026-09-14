module "dns" {
  source = "../../modules/dns-zone"

  zone_name                   = var.domain
  alias_names                 = [var.domain, local.wildcard]
  alias_target_domain_name    = module.web.distribution_domain_name
  alias_target_hosted_zone_id = module.web.distribution_hosted_zone_id
}
