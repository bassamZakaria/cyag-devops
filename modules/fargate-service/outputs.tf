output "ecr_repository_url" {
  description = "Repository the application image is pushed to and the task definition pulls from."
  value       = aws_ecr_repository.app.repository_url
}

output "ecr_repository_arn" {
  description = "ARN of the application repository, for the policies that may push to it."
  value       = aws_ecr_repository.app.arn
}

output "cluster_name" {
  description = "ECS cluster running the application task."
  value       = aws_ecs_cluster.main.name
}

output "service_name" {
  description = "ECS service running the application task."
  value       = aws_ecs_service.app.name
}

output "cloud_map_service_arn" {
  description = "Cloud Map service an API Gateway private integration points at."
  value       = aws_service_discovery_service.app.arn
}

output "task_role_arn" {
  description = "Role the containers run as; the one a bucket policy grants."
  value       = aws_iam_role.task.arn
}

output "execution_role_arn" {
  description = "Role ECS pulls the image and reads the secrets with."
  value       = aws_iam_role.execution.arn
}

output "log_group_name" {
  description = "CloudWatch log group the containers write to."
  value       = aws_cloudwatch_log_group.app.name
}

output "efs_file_system_id" {
  description = "Filesystem holding the data directory."
  value       = aws_efs_file_system.data.id
}

output "data_volume_name" {
  description = "Name a sidecar definition mounts to reach the same data directory."
  value       = var.data_volume_name
}
