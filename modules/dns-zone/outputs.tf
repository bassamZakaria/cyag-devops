output "zone_id" {
  description = "Zone every record for this domain, including certificate validation, is written into."
  value       = aws_route53_zone.main.zone_id
}

output "zone_name" {
  description = "Name of the hosted zone."
  value       = aws_route53_zone.main.name
}

output "name_servers" {
  description = "Nameservers to enter at the registrar for the domain."
  value       = aws_route53_zone.main.name_servers
}
