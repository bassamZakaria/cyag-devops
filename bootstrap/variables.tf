variable "region" {
  description = "AWS region holding the state bucket and lock table."
  type        = string
  default     = "eu-central-1"
}

variable "project" {
  description = "Value of the Project tag on the state bucket and lock table."
  type        = string
  default     = "cyag"
}

variable "state_bucket" {
  description = "Globally unique S3 bucket name that holds the Terraform state of every app root, under the key apps/<app>/<env>.tfstate."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.state_bucket))
    error_message = "state_bucket must be a valid S3 bucket name."
  }
}

variable "lock_table" {
  description = "DynamoDB table name used for Terraform state locking by every app root."
  type        = string
  default     = "cyag-tfstate-lock"
}
