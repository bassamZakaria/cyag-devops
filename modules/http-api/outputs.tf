output "api_id" {
  description = "Identifier of the HTTP API."
  value       = aws_apigatewayv2_api.main.id
}

output "api_endpoint" {
  description = "Endpoint of the HTTP API, with its https:// scheme."
  value       = aws_apigatewayv2_api.main.api_endpoint
}

output "api_domain_name" {
  description = "Host part of the endpoint, the form a CloudFront custom origin takes."
  value       = replace(aws_apigatewayv2_api.main.api_endpoint, "https://", "")
}

output "log_group_name" {
  description = "CloudWatch log group the access logs are written to."
  value       = aws_cloudwatch_log_group.api.name
}
