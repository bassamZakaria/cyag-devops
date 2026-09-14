variable "zone_name" {
  description = "Apex domain the hosted zone is created for."
  type        = string
}

variable "alias_names" {
  description = "Record names pointed at the alias target, such as the apex and its wildcard."
  type        = list(string)
  default     = []
}

variable "alias_record_types" {
  description = "Record types created for every alias name."
  type        = list(string)
  default     = ["A", "AAAA"]
}

variable "alias_target_domain_name" {
  description = "Domain name of the distribution or load balancer the alias records point at."
  type        = string
  default     = null
}

variable "alias_target_hosted_zone_id" {
  description = "Hosted zone id of the alias target, the second half of an alias record."
  type        = string
  default     = null
}
