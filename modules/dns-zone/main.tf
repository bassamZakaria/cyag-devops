resource "aws_route53_zone" "main" {
  name = var.zone_name
}

resource "aws_route53_record" "alias" {
  for_each = {
    for pair in setproduct(var.alias_names, var.alias_record_types) :
    "${pair[0]}-${pair[1]}" => {
      name = pair[0]
      type = pair[1]
    }
  }

  zone_id = aws_route53_zone.main.zone_id
  name    = each.value.name
  type    = each.value.type

  alias {
    name                   = var.alias_target_domain_name
    zone_id                = var.alias_target_hosted_zone_id
    evaluate_target_health = false
  }
}
