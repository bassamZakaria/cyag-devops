variable "name" {
  description = "Name prefix every resource in this module is named and tagged with."
  type        = string
}

variable "region" {
  description = "Region the log group lives in; the awslogs driver is configured with it."
  type        = string
}

variable "vpc_id" {
  description = "VPC the service, its mount targets and its Cloud Map namespace live in."
  type        = string
}

variable "subnet_ids" {
  description = "Subnets the task, the EFS mount targets and the public IP live in."
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Security group the task runs in."
  type        = string
}

variable "efs_security_group_id" {
  description = "Security group the EFS mount targets sit in."
  type        = string
}

variable "container_name" {
  description = "Name of the application container in the task definition."
  type        = string
  default     = "app"
}

variable "container_port" {
  description = "Port the application container listens on and the Cloud Map service registers."
  type        = number
  default     = 8080
}

variable "image_tag" {
  description = "Tag of the application image in this module's ECR repository the task definition runs."
  type        = string
}

variable "image_retention_count" {
  description = "Number of images the ECR lifecycle policy keeps."
  type        = number
  default     = 10
}

variable "cpu" {
  description = "Fargate CPU units for the task."
  type        = number
}

variable "memory" {
  description = "Fargate memory in MiB for the task."
  type        = number
}

variable "desired_count" {
  description = "Number of tasks the ECS service keeps running."
  type        = number
  default     = 1
}

variable "log_group_name" {
  description = "CloudWatch log group the containers write to; defaults to /ecs/<name> when null."
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "Days CloudWatch keeps the task logs."
  type        = number
  default     = 14
}

variable "container_environment" {
  description = "Plain environment variables of the application container, in the order they are rendered."
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "container_secrets" {
  description = "Secrets of the application container, each an SSM or Secrets Manager ARN the execution role can read."
  type = list(object({
    name      = string
    valueFrom = string
  }))
  default = []
}

variable "secret_parameter_arns" {
  description = "Resources the execution role may call ssm:GetParameters on; wildcards are allowed."
  type        = list(string)
  default     = []
}

variable "health_check" {
  description = "Docker health check of the application container; no health check is set when null."
  type = object({
    command      = list(string)
    interval     = number
    timeout      = number
    retries      = number
    start_period = number
  })
  default = null
}

variable "sidecar_container_definitions" {
  description = "Extra container definitions appended to the application container, already in ECS JSON shape."
  type        = any
  default     = []
}

variable "container_insights" {
  description = "Turns on Container Insights on the cluster; RunningTaskCount is published only while it is on."
  type        = bool
  default     = false
}

variable "data_volume_name" {
  description = "Name of the EFS-backed task volume the containers mount."
  type        = string
  default     = "data"
}

variable "data_mount_path" {
  description = "Path the EFS volume is mounted at inside the application container."
  type        = string
  default     = "/data"
}

variable "efs_root_directory" {
  description = "Directory on the filesystem the access point exposes as the volume root."
  type        = string
  default     = "/data"
}

variable "efs_posix_uid" {
  description = "POSIX user id the access point enforces and owns its root directory with."
  type        = number
  default     = 1000
}

variable "efs_posix_gid" {
  description = "POSIX group id the access point enforces and owns its root directory with."
  type        = number
  default     = 1000
}

variable "efs_root_permissions" {
  description = "Permissions the access point creates its root directory with."
  type        = string
  default     = "0755"
}

variable "efs_transition_to_ia" {
  description = "Lifecycle rule moving cold files to infrequent access."
  type        = string
  default     = "AFTER_30_DAYS"
}

variable "task_bucket_arn" {
  description = "Bucket the task role may read, write and list; no S3 grant is made when null."
  type        = string
  default     = null
}

variable "deployment_minimum_healthy_percent" {
  description = "Lower bound of healthy tasks during a deployment."
  type        = number
  default     = 100
}

variable "deployment_maximum_percent" {
  description = "Upper bound of running tasks during a deployment."
  type        = number
  default     = 200
}
