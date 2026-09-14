module "web" {
  source = "../../modules/static-site"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name                      = local.name
  bucket_name               = "${local.name}-web-${random_id.bucket_suffix.hex}"
  domain_name               = var.domain
  subject_alternative_names = [local.wildcard]
  aliases                   = [var.domain, local.wildcard]
  hosted_zone_id            = aws_route53_zone.main.zone_id

  error_responses = [
    {
      error_code         = 403
      response_code      = 200
      response_page_path = "/index.html"
    },
    {
      error_code         = 404
      response_code      = 200
      response_page_path = "/index.html"
    },
  ]

  api_origin_domain_name = module.api.api_domain_name

  # requireOriginSecret (apps/server/src/tenant-router.ts) 403s every /api/*
  # request without this header, so a direct hit on the API Gateway
  # endpoint — skipping CloudFront — is refused.
  api_origin_custom_header_name  = "x-mezan-origin"
  api_origin_custom_header_value = random_password.origin_secret.result

  # CloudFront replaces Host with the origin's own name before the request
  # leaves the edge, so the tenant subdomain the viewer asked for survives only
  # in this header; apps/server/src/tenant-resolver.ts reads it back.
  viewer_request_function_name = "${local.name}-forwarded-host"
  viewer_request_function_code = <<-EOT
    function handler(event) {
      var request = event.request;
      request.headers['x-forwarded-host'] = { value: request.headers.host.value };
      return request;
    }
  EOT
}
