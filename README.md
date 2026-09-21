# cyag-devops

The infrastructure of every Cyag application, as Terraform. One state bucket,
one set of modules, one root per application. Mezan is the first application;
`apps/mezan` is its cloud edition — the web bundle on S3 behind CloudFront, one
Fargate task on an EFS data directory with a backup sidecar, an HTTP API in
front of it, and the Route 53 zone that serves the domain and every tenant
subdomain. About 11 to 13 USD a month.

Nothing here is created by hand. The application repositories hold application
code; this repository holds everything AWS.

```
bootstrap/                 one state bucket and one lock table for every app
modules/
  network/                 VPC, two public subnets, internet gateway, security groups
  fargate-service/         ECR, cluster, task definition, service, Cloud Map, EFS, logs, IAM
  http-api/                API Gateway HTTP API and a VPC link to a Cloud Map service
  static-site/             S3 and CloudFront, its function and error mapping, ACM in us-east-1
  dns-zone/                hosted zone and alias records
  github-oidc/             the account's OIDC provider and the per-repository roles
apps/mezan/                calls the modules; envs/, variables.tf, outputs.tf, providers.tf
.github/workflows/mezan-deploy.yml
```

Region is `eu-central-1`. The CloudFront certificate is issued in `us-east-1`
through the `aws.us_east_1` provider alias, because CloudFront reads viewer
certificates only from that region.

## One-time bootstrap

`bootstrap/` is applied once by hand and keeps its own state on your machine.
It creates the S3 bucket and DynamoDB table every app root then locks and
stores its state in, under the key `apps/<app>/<env>.tfstate`.

```sh
cd bootstrap
terraform init
terraform apply -var 'state_bucket=cyag-tfstate-<something-unique>'
terraform output
```

Commit nothing from that directory: `terraform.tfstate` is git-ignored and
belongs in a password manager or a private backup.

## Applying an app root

```sh
cd apps/mezan
terraform init \
  -backend-config="bucket=cyag-tfstate-<something-unique>" \
  -backend-config="dynamodb_table=cyag-tfstate-lock" \
  -backend-config="region=eu-central-1"

export TF_VAR_platform_owner_password='<a long password you keep>'
terraform plan  -var-file=envs/demo.tfvars -var 'image_tag=<sha>'
terraform apply -var-file=envs/demo.tfvars -var 'image_tag=<sha>'
```

`providers.tf` already carries the key `apps/mezan/demo.tfstate`; another
environment overrides it with `-backend-config="key=apps/mezan/<env>.tfstate"`,
which is what the workflow does.

`envs/demo.tfvars` ships with `domain = "example.invalid"`. Replace it with the
domain you own before the first apply — the ACM certificate cannot be validated
otherwise and the apply will sit waiting. The first apply creates the hosted
zone; enter `terraform output hosted_zone_name_servers` at the registrar, and
re-run the apply once the delegation is live.

`platform_owner_password` is required and is never written to a tfvars file. It
seeds the platform owner on the first start of the server and is then ignored
on every later apply, so changing the password in the console sticks.
`origin_secret` needs no variable: `secrets.tf` generates it, stores it in SSM,
the app container reads it as `MEZAN_ORIGIN_SECRET`, and CloudFront sends it to
the API origin as `x-mezan-origin`. A request that reaches the API Gateway
endpoint directly — bypassing CloudFront — carries no such header and gets a
403.

## The store reviewers' environment

`envs/review.tfvars` is a second, separate stack of the same root — its own
VPC, Fargate task, EFS disk, CloudFront distribution and hosted zone, under
the state key `apps/mezan/review.tfstate`. Apple and Google reviewers sign in
to it from the Mezan phone app, so it differs from `demo` in three ways:

- `review_tenant_code` makes the server seed one tenant with the demo data on
  its first start and move every account in it onto a PIN generated here
  (`random_password.review_pin`, stored at `/mezan/review/review-pin`). The
  PIN published in the mezan-erp repository opens nothing.
- `support_email` is printed on the privacy and account-deletion pages the
  store listings link to. Both pages are served by the server under `/legal/*`,
  which CloudFront routes to the API origin (`api_origin_extra_path_patterns`).
- There is no basic auth and no cold start: the task is always on and the
  data lives on EFS, so a reviewer's own writes survive a redeploy.

Before the first apply, replace every `example.invalid` value and the state
bucket in `envs/review.tfvars`. The domain gets its own hosted zone; if it is a
subdomain of a zone you already run, add its `hosted_zone_name_servers` as an
`NS` record in the parent zone. If `demo` was applied first, set
`create_oidc_provider = false` and `oidc_provider_arn` to demo's output.

```sh
terraform init -reconfigure \
  -backend-config="bucket=<state bucket>" \
  -backend-config="dynamodb_table=cyag-tfstate-lock" \
  -backend-config="key=apps/mezan/review.tfstate" \
  -backend-config="region=eu-central-1"
terraform apply -var-file=envs/review.tfvars -var 'image_tag=<sha>'
aws ssm get-parameter --name /mezan/review/review-pin --with-decryption \
  --query Parameter.Value --output text
```

The workflow applies it on `workflow_dispatch` with `environment: review`, or on
a `repository_dispatch` whose payload says `"environment": "review"`.

## How a deploy flows

1. The Mezan repository builds the ARM64 image on a push to `main`, assumes its
   **app-ci** role, pushes the image to ECR under the commit SHA, syncs
   `apps/web/dist` into the web bucket and invalidates the distribution.
2. It then sends a `repository_dispatch` of type `mezan-deploy` to this
   repository with `{ "image_tag": "<sha>", "environment": "demo" }`.
3. `.github/workflows/mezan-deploy.yml` assumes the **deploy** role and runs
   `terraform apply` with that tag, which registers the new task definition and
   rolls the service.

The same workflow also runs on `workflow_dispatch`, and on a push to `main`
that touches `apps/mezan/**` or `modules/**`. On such a push no tag is given,
so it re-applies the tag already in state (`terraform output -raw image_tag`);
if state holds none, it skips the apply with a notice rather than deploying
`latest` over a running service. Applies are serialised per environment by a
concurrency group.

A deploy is a gap, not an overlap: the service runs at minimum 0 percent and
maximum 100 percent healthy, so the old task stops before the new one starts.
Every tenant database is a single SQLite file opened in exclusive locking mode,
and a second task would be a second writer.

## What each repository must hold

This repository, `bassamZakaria/cyag-devops`:

| Kind | Name | Value |
|---|---|---|
| Secret | `AWS_DEPLOY_ROLE_ARN` | `terraform output -raw deploy_role_arn` |
| Secret | `MEZAN_PLATFORM_OWNER_PASSWORD` | Only read on the very first apply |
| Variable | `TF_STATE_BUCKET` | The bootstrap state bucket |
| Variable | `TF_STATE_LOCK_TABLE` | The bootstrap lock table |

The application repository, `bassamZakaria/mezan-erp`:

| Kind | Name | Value |
|---|---|---|
| Secret | `AWS_APP_CI_ROLE_ARN` | `terraform output -raw app_ci_role_arn` |
| Secret | `DEVOPS_DISPATCH_TOKEN` | A fine-grained personal access token scoped to this repository with Contents: read and write, which is what `repository_dispatch` requires |
| Variable | `ECR_REPOSITORY_URL` | `terraform output -raw ecr_repository_url` |
| Variable | `WEB_BUCKET` | `terraform output -raw web_bucket` |
| Variable | `CLOUDFRONT_DISTRIBUTION_ID` | `terraform output -raw cloudfront_distribution_id` |

Both roles are assumed through GitHub's OIDC provider, and each trusts exactly
`repo:<owner/name>:ref:refs/heads/main`, so no pull-request branch can assume
one and there are no long-lived AWS keys anywhere. The app-ci role can push to
the Mezan ECR repository, write the web bucket and invalidate the distribution,
and nothing else; only the deploy role can change infrastructure.

## Adding an app

1. `mkdir apps/<app>` with `providers.tf` (backend key `apps/<app>/<env>.tfstate`),
   `variables.tf`, `outputs.tf` and `envs/<env>.tfvars`.
2. Call the modules it needs. They take no Mezan-specific values; everything
   application-shaped — container environment, secrets, sidecars, the health
   check, throttling, error mapping — is an input set from the app root.
3. In `modules/github-oidc`, leave `create_provider` false and pass
   `provider_arn = <the Mezan root's oidc_provider_arn>`. An AWS account holds
   exactly one provider for `token.actions.githubusercontent.com`, and Mezan,
   as the first app, creates it.
4. Add `.github/workflows/<app>-deploy.yml` beside the Mezan one.

## Narrowing the deploy role

`deploy_role_admin` defaults to `true`, which attaches `AdministratorAccess`:
`terraform apply` creates VPCs, IAM roles, CloudFront distributions and ACM
certificates, and a hand-written policy for that drifts every time the
footprint changes. Once it stops changing, set `deploy_role_admin = false` and
replace it with the services the apply actually touches — run the apply once
with CloudTrail on and read the calls off it. The inline policy in the module
(ECR push, ECS update, the web bucket, CloudFront invalidation, the state
bucket and lock table) is what the workflow's own steps need and stays either
way.

## Price class

`PriceClass_100` is Europe, Israel and North America only. Egypt is served out
of the European edges, which is one extra hop and a few tens of milliseconds;
`PriceClass_All` adds the Middle East edges and roughly doubles the delivery
price for a demo that does not need them.

## Cost

| Item | Monthly |
|---|---|
| Fargate, 0.25 vCPU / 0.5 GB, always on | ≈ 9 USD |
| API Gateway HTTP API | < 1 USD |
| Route 53 hosted zone | 0.50 USD |
| EFS, S3, ECR, CloudWatch logs | cents |
| CloudFront, ACM | free tier |
| **Total** | **≈ 11–13 USD** |
