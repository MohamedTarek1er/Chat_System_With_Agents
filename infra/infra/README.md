# Terraform: Multi-Agent RAG Document QA System

Terraform configuration that describes the AWS infrastructure needed to run the
application (a FastAPI service with a built-in web UI, vector database, voice and
OCR features). **Nothing is deployed:** the project is only initialised, validated
and planned, as required by the task.

## Architecture

```
Internet
   |
   v
[ Application Load Balancer ]   public subnets (2 AZs)     <- security group: 80/443 from allowed CIDRs
   |
   v
[ ECS Fargate task: FastAPI + UI ]   private subnets       <- security group: app port from the ALB only
   |            |             |
   |            |             +--> NAT gateway --> LLM API (OpenRouter), ECR
   |            +--> Secrets Manager (LLM API key)
   +--> [ EFS ] chroma_db / uploads / reports               <- security group: NFS from the app only
```

One container serves both the API and the web UI, so a single port and a single
service are enough.

## Layout

| Path | Purpose |
|---|---|
| `providers.tf` | Terraform and provider versions, AWS provider, offline mode |
| `variables.tf` | Every input, with types, defaults and validation |
| `main.tf` | Wires the modules together |
| `outputs.tf` | Values worth knowing after a deployment |
| `terraform.tfvars.example` | Example values (copy to `terraform.tfvars`) |
| `modules/network` | VPC, subnets, NAT, routes, three security groups |
| `modules/registry` | ECR repository with a cleanup policy |
| `modules/storage` | EFS file system, mount targets, one access point per folder, backups |
| `modules/service` | Secret, logs, IAM roles, load balancer, ECS cluster, task and service |

## Variables

All variables have defaults, so `terraform plan` runs without a tfvars file.
The ones you will normally set:

| Variable | Default | Meaning |
|---|---|---|
| `aws_region` | `eu-central-1` | Region |
| `availability_zones` | two zones of that region | Must match the region |
| `llm_model` | `openai/gpt-4o-mini` | Example value; set your own model name |
| `image_tag` | `latest` | Image tag to run |
| `task_cpu` / `task_memory` | `2048` / `8192` | Fargate size (the AI models need memory) |
| `certificate_arn` | empty | Set to enable HTTPS (browsers need HTTPS for the microphone) |
| `allowed_ingress_cidrs` | `0.0.0.0/0` | Who can reach the load balancer |
| `offline_mode` | `true` | See below |

Other inputs (CIDR blocks, health check, log retention, persistent folders,
extra environment variables, tags) are documented in `variables.tf`.

## Offline mode

By default the AWS provider checks credentials and the account. With
`offline_mode = true` (the default) it skips those checks and uses placeholder
keys, so `terraform plan` works with no AWS account. The configuration also avoids
any lookup that needs AWS (availability zones are a variable). For a real
deployment set `offline_mode = false` and use real credentials.

## Initialise, validate and plan

Requires Terraform 1.6 or newer (`terraform -version`) and internet access to
download the AWS provider.

```bash
cd infra
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

To keep the output for the submission: `terraform plan -no-color > plan-output.txt`.
Do **not** run `terraform apply`.

## Secrets

The LLM API key is never stored in Terraform. Terraform creates an empty Secrets
Manager entry (`llm_secret_arn` output); after a real deployment, store the key with
the AWS CLI (`aws secretsmanager put-secret-value`). The container receives it as
`OPENAI_API_KEY`.

## Design limits

- **One task only.** Chroma in local mode stores data in SQLite, which should not be
  opened by several tasks or relied on over a network file system under load.
  `desired_count` is validated to stay at 1, and deployments stop the old task before
  starting the new one. For several tasks, move the vector store to a managed database.
- **Cost.** The NAT gateway and a 2 vCPU / 8 GB task run all day. Destroy the stack
  when it is not needed.
- **State** is local. A team should use an S3 backend with locking.
- **Image.** The repository has no Dockerfile yet. The image must listen on
  `0.0.0.0:8000`, run from `/app`, and keep its data in `/app/chroma_db`,
  `/app/uploads` and `/app/reports` (change `persistent_paths` if different).
- **Application settings** such as the model name reach the container as environment
  variables; add more through `extra_environment`.

## Future work

Dockerfile and CI pipeline that pushes to ECR, HTTPS with a custom domain, remote
state, auto-scaling after moving to a shared vector store, and alarms on the ALB and ECS.
