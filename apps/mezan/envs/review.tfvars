environment          = "review"
domain               = "review.example.invalid"
tenant_domain        = "review.example.invalid"
image_tag            = "latest"
platform_owner_email = "owner@example.invalid"
deploy_repository    = "bassamZakaria/cyag-devops"
app_ci_repository    = "bassamZakaria/mezan-erp"
state_bucket         = "cyag-tfstate-change-me"
state_lock_table     = "cyag-tfstate-lock"

review_tenant_code = "review"
support_email      = "support@example.invalid"

# The account holds one GitHub OIDC provider. If the demo environment was applied
# first, set create_oidc_provider = false and oidc_provider_arn to its
# `terraform output -raw oidc_provider_arn`; if this environment is the first, leave both as they are.
create_oidc_provider = true
oidc_provider_arn    = null
