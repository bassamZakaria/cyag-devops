resource "aws_ssm_parameter" "platform_owner_email" {
  name  = "/mezan/${var.environment}/platform-owner-email"
  type  = "SecureString"
  value = var.platform_owner_email
}

resource "aws_ssm_parameter" "platform_owner_password" {
  name  = "/mezan/${var.environment}/platform-owner-password"
  type  = "SecureString"
  value = var.platform_owner_password

  # The owner changes this password in the console after the first login.
  # Without this, every apply would push the initial value back over it.
  lifecycle {
    ignore_changes = [value]
  }
}

# Shared between the app container (env.ts reads MEZAN_ORIGIN_SECRET) and
# CloudFront's custom origin header on the API origin (cdn.tf), so a direct
# hit on the API Gateway endpoint — bypassing CloudFront entirely — 403s.
resource "random_password" "origin_secret" {
  length  = 40
  special = false
}

resource "aws_ssm_parameter" "origin_secret" {
  name  = "/mezan/${var.environment}/origin-secret"
  type  = "SecureString"
  value = random_password.origin_secret.result
}

# The store reviewers' PIN for every account in the reviewer tenant. Generated
# here, never written to a tfvars file; the owner reads it from SSM into the
# App Store Connect and Play Console review notes.
resource "random_password" "review_pin" {
  count = var.review_tenant_code == null ? 0 : 1

  length  = 6
  special = false
  upper   = false
  lower   = false
  numeric = true

  lifecycle {
    # apps/server refuses to start on the PIN published in the mezan-erp repository.
    postcondition {
      condition     = self.result != "123456"
      error_message = "The generated reviewer PIN collided with the published demo PIN; taint random_password.review_pin and re-apply."
    }
  }
}

resource "aws_ssm_parameter" "review_pin" {
  count = var.review_tenant_code == null ? 0 : 1

  name  = "/mezan/${var.environment}/review-pin"
  type  = "SecureString"
  value = random_password.review_pin[0].result
}
