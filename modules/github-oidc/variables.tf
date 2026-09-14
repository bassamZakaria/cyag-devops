variable "name" {
  description = "Name prefix the roles are named with."
  type        = string
}

variable "create_provider" {
  description = "Creates the account-wide OIDC provider for token.actions.githubusercontent.com. An account holds exactly one, so this is true in the first app that adopts this module and false in every later one, which passes provider_arn instead."
  type        = bool
  default     = false
}

variable "provider_arn" {
  description = "ARN of the OIDC provider to trust when create_provider is false."
  type        = string
  default     = null

  validation {
    condition     = var.provider_arn == null || can(regex("^arn:aws:iam::[0-9]{12}:oidc-provider/", coalesce(var.provider_arn, "")))
    error_message = "provider_arn must be an IAM OIDC provider ARN."
  }
}

variable "deploy_repository" {
  description = "owner/name of the repository whose workflow assumes the deploy role, the one that runs terraform apply."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.deploy_repository))
    error_message = "deploy_repository must look like owner/name."
  }
}

variable "deploy_branch" {
  description = "Branch of deploy_repository whose runs may assume the deploy role."
  type        = string
  default     = "main"
}

variable "app_ci_repository" {
  description = "owner/name of the application repository whose workflow pushes images and the web bundle; no app-ci role is created when null."
  type        = string
  default     = null

  validation {
    condition     = var.app_ci_repository == null || can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", coalesce(var.app_ci_repository, "")))
    error_message = "app_ci_repository must look like owner/name."
  }
}

variable "app_ci_branch" {
  description = "Branch of app_ci_repository whose runs may assume the app-ci role."
  type        = string
  default     = "main"
}

variable "deploy_role_admin" {
  description = "Attaches AdministratorAccess to the deploy role so terraform apply can create anything."
  type        = bool
  default     = true
}

variable "region" {
  description = "Region the state lock table lives in."
  type        = string
}

variable "state_bucket" {
  description = "Bootstrap state bucket the deploy role may read and write."
  type        = string
}

variable "state_lock_table" {
  description = "Bootstrap lock table the deploy role may lock."
  type        = string
}

variable "ecr_repository_arn" {
  description = "Repository both roles may push the application image to."
  type        = string
}

variable "web_bucket_arn" {
  description = "Bucket both roles may sync the built client into."
  type        = string
}

variable "cloudfront_distribution_arn" {
  description = "Distribution both roles may invalidate."
  type        = string
}
