data "aws_iam_policy_document" "app_ci_assume_role" {
  count = var.app_ci_repository == null ? 0 : 1

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.app_ci_repository}:ref:refs/heads/${var.app_ci_branch}"]
    }
  }
}

resource "aws_iam_role" "app_ci" {
  count = var.app_ci_repository == null ? 0 : 1

  name               = "${var.name}-app-ci"
  description        = "Assumed by the application repository through OIDC to push the image and publish the client. It cannot change infrastructure."
  assume_role_policy = data.aws_iam_policy_document.app_ci_assume_role[0].json
}

data "aws_iam_policy_document" "app_ci" {
  count = var.app_ci_repository == null ? 0 : 1

  statement {
    sid       = "EcrLogin"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid       = "EcrPush"
    effect    = "Allow"
    actions   = local.ecr_push_actions
    resources = [var.ecr_repository_arn]
  }

  statement {
    sid       = "WebBucketSync"
    effect    = "Allow"
    actions   = ["s3:ListBucket", "s3:PutObject", "s3:DeleteObject"]
    resources = [var.web_bucket_arn, "${var.web_bucket_arn}/*"]
  }

  statement {
    sid       = "CloudFrontInvalidation"
    effect    = "Allow"
    actions   = ["cloudfront:CreateInvalidation"]
    resources = [var.cloudfront_distribution_arn]
  }
}

resource "aws_iam_role_policy" "app_ci" {
  count = var.app_ci_repository == null ? 0 : 1

  name   = "app-ci"
  role   = aws_iam_role.app_ci[0].id
  policy = data.aws_iam_policy_document.app_ci[0].json
}
