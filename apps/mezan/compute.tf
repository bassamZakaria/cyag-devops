data "aws_caller_identity" "current" {}

module "app" {
  source = "../../modules/fargate-service"

  name                  = local.name
  region                = local.region
  vpc_id                = module.network.vpc_id
  subnet_ids            = module.network.public_subnet_ids
  app_security_group_id = module.network.app_security_group_id
  efs_security_group_id = module.network.efs_security_group_id

  container_port     = local.app_port
  image_tag          = var.image_tag
  cpu                = var.app_cpu
  memory             = var.app_memory
  desired_count      = var.desired_count
  log_retention_days = var.log_retention_days
  log_group_name     = local.log_group_name
  container_insights = var.alarm_email != null
  task_bucket_arn    = aws_s3_bucket.backup.arn

  secret_parameter_arns = ["arn:aws:ssm:${local.region}:${data.aws_caller_identity.current.account_id}:parameter/mezan/${var.environment}/*"]

  container_environment = concat(
    [
      { name = "NODE_ENV", value = "production" },
      { name = "PORT", value = tostring(local.app_port) },
      { name = "MEZAN_PLATFORM_DIR", value = "/data" },
      { name = "MEZAN_SQLITE_EXCLUSIVE", value = "1" },
      { name = "MEZAN_TENANT_DOMAIN", value = local.tenant_domain },
      { name = "MEZAN_TRUST_PROXY", value = "1" },
    ],
    var.support_email == null ? [] : [{ name = "MEZAN_SUPPORT_EMAIL", value = var.support_email }],
    var.review_tenant_code == null ? [] : [{ name = "MEZAN_REVIEW_TENANT_CODE", value = var.review_tenant_code }],
  )

  container_secrets = concat([
    {
      name      = "MEZAN_PLATFORM_OWNER_EMAIL"
      valueFrom = aws_ssm_parameter.platform_owner_email.arn
    },
    {
      name      = "MEZAN_PLATFORM_OWNER_PASSWORD"
      valueFrom = aws_ssm_parameter.platform_owner_password.arn
    },
    {
      name      = "MEZAN_ORIGIN_SECRET"
      valueFrom = aws_ssm_parameter.origin_secret.arn
    },
    ], [
    for pin in aws_ssm_parameter.review_pin : { name = "MEZAN_REVIEW_PIN", valueFrom = pin.arn }
  ])

  health_check = {
    command = [
      "CMD-SHELL",
      "node -e \"fetch('http://127.0.0.1:${local.app_port}/healthz').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))\"",
    ]
    interval     = 30
    timeout      = 5
    retries      = 3
    start_period = 30
  }

  sidecar_container_definitions = [
    {
      name      = "backup"
      image     = "public.ecr.aws/aws-cli/aws-cli:2.31.19"
      essential = false

      # NOT readOnly: the sidecar has to `mkdir -p /data/backups` on a fresh
      # filesystem, and `aws s3 sync` on a directory that does not exist is an
      # error, not an empty sync. A read-only mount forbids the mkdir, so the
      # sidecar would crash-loop until the app happened to create the
      # directory first. It still only ever reads what it syncs.
      mountPoints = [
        {
          sourceVolume  = "data"
          containerPath = "/data"
          readOnly      = false
        },
      ]

      entryPoint = ["/bin/sh", "-c"]
      command = [
        "mkdir -p /data/backups; while true; do aws s3 sync /data/backups s3://${aws_s3_bucket.backup.id}/backups --only-show-errors; sleep ${var.backup_interval_minutes * 60}; done",
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = local.log_group_name
          "awslogs-region"        = local.region
          "awslogs-stream-prefix" = "backup"
        }
      }
    },
  ]

  # One writer: the old task must stop before the new one opens the tenant
  # files, so the deployment window is a gap, not an overlap.
  deployment_minimum_healthy_percent = 0
  deployment_maximum_percent         = 100
}
