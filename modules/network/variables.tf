variable "name" {
  description = "Name prefix every resource in this module is named and tagged with."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 range of the VPC; the two public subnets are /24s cut out of it."
  type        = string
}

variable "app_port" {
  description = "TCP port the application listens on; the VPC link reaches the task on it."
  type        = number
  default     = 8080
}

variable "app_security_group_description" {
  description = "Description of the security group the application task runs in."
  type        = string
  default     = "Application task."
}

variable "efs_security_group_description" {
  description = "Description of the security group the EFS mount targets sit in."
  type        = string
  default     = "EFS mount targets."
}
