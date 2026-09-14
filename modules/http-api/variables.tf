variable "name" {
  description = "Name prefix the API, the VPC link and the log group are named with."
  type        = string
}

variable "subnet_ids" {
  description = "Subnets the VPC link places its network interfaces in."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security groups the VPC link's network interfaces belong to."
  type        = list(string)
}

variable "cloud_map_service_arn" {
  description = "Cloud Map service the private integration forwards to; its SRV registration carries the port."
  type        = string
}

variable "log_retention_days" {
  description = "Days CloudWatch keeps the access logs."
  type        = number
  default     = 14
}

variable "throttling_burst_limit" {
  description = "Requests the default stage lets through in a burst."
  type        = number
  default     = 100
}

variable "throttling_rate_limit" {
  description = "Steady-state requests per second the default stage lets through."
  type        = number
  default     = 50
}
