output "bucket" {
  description = "Bucket the built client is synced into."
  value       = aws_s3_bucket.web.id
}

output "bucket_arn" {
  description = "ARN of the web bucket, for the policies that may write to it."
  value       = aws_s3_bucket.web.arn
}

output "distribution_id" {
  description = "Distribution to invalidate after a sync."
  value       = aws_cloudfront_distribution.main.id
}

output "distribution_arn" {
  description = "ARN of the distribution, for the policies that may invalidate it."
  value       = aws_cloudfront_distribution.main.arn
}

output "distribution_domain_name" {
  description = "Domain name of the distribution; the target of the alias records."
  value       = aws_cloudfront_distribution.main.domain_name
}

output "distribution_hosted_zone_id" {
  description = "Zone id of the distribution, the second half of an alias record."
  value       = aws_cloudfront_distribution.main.hosted_zone_id
}

output "certificate_arn" {
  description = "The validated certificate the distribution serves."
  value       = aws_acm_certificate_validation.main.certificate_arn
}
