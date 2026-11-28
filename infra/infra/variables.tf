# ---------- General ----------

variable "aws_region" {
  description = "AWS region the infrastructure would be deployed to."
  type        = string
  default     = "eu-central-1"
}

variable "offline_mode" {
  description = "When true, the AWS provider skips credential and account checks so 'terraform plan' works without an AWS account. Set to false for a real deployment."
  type        = bool
  default     = true
}

variable "project_name" {
  description = "Short project name, used as a prefix for resource names."
  type        = string
  default     = "multi-agent-rag"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "tags" {
  description = "Extra tags added to every resource."
  type        = map(string)
  default     = {}
}

# ---------- Network ----------

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Two availability zones in the chosen region (one subnet of each kind per zone)."
  type        = list(string)
  default     = ["eu-central-1a", "eu-central-1b"]

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Provide at least two availability zones (the load balancer needs two)."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks of the public subnets (load balancer, NAT gateway)."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks of the private subnets (application tasks, file system)."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "allowed_ingress_cidrs" {
  description = "Networks allowed to reach the load balancer."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "certificate_arn" {
  description = "ACM certificate ARN. Leave empty for HTTP only; set it to enable HTTPS (needed for browser microphone access outside localhost)."
  type        = string
  default     = ""
}

# ---------- Application container ----------

variable "image_tag" {
  description = "Tag of the application image in the ECR repository."
  type        = string
  default     = "latest"
}

variable "container_port" {
  description = "Port the FastAPI application listens on."
  type        = number
  default     = 8000
}

variable "task_cpu" {
  description = "Fargate CPU units (1024 = 1 vCPU). The AI models need at least 2 vCPU."
  type        = number
  default     = 2048

  validation {
    condition     = contains([256, 512, 1024, 2048, 4096], var.task_cpu)
    error_message = "task_cpu must be one of 256, 512, 1024, 2048, 4096."
  }
}

variable "task_memory" {
  description = "Fargate memory in MiB. Must be a valid pair with task_cpu (2048 CPU allows 4096-16384)."
  type        = number
  default     = 8192
}

variable "desired_count" {
  description = "Number of application tasks. Keep at 1: Chroma (local mode) stores data in SQLite on a shared volume, which must not be opened by several tasks."
  type        = number
  default     = 1

  validation {
    condition     = var.desired_count == 1
    error_message = "desired_count must be 1 (see the README, 'Design limits')."
  }
}

variable "health_check_path" {
  description = "Path the load balancer calls to check the application is healthy."
  type        = string
  default     = "/health"
}

variable "health_check_grace_period" {
  description = "Seconds ECS waits before health checks can stop a new task (the AI models load slowly)."
  type        = number
  default     = 300
}

variable "alb_idle_timeout" {
  description = "Seconds the load balancer keeps a request open. Queries make several LLM calls, so 60 is too short."
  type        = number
  default     = 120
}

variable "persistent_paths" {
  description = "Folders kept on the shared file system: name => path inside the container."
  type        = map(string)
  default = {
    chroma_db = "/app/chroma_db"
    uploads   = "/app/uploads"
    reports   = "/app/reports"
  }
}

variable "log_retention_days" {
  description = "How long application logs are kept in CloudWatch."
  type        = number
  default     = 14
}

# ---------- Application settings (not secrets) ----------

variable "llm_base_url" {
  description = "Base URL of the OpenAI-compatible LLM API."
  type        = string
  default     = "https://openrouter.ai/api/v1"
}

variable "llm_model" {
  description = "LLM model name passed to the application as OPENAI_MODEL (example value; set your own)."
  type        = string
  default     = "openai/gpt-4o-mini"
}

variable "whisper_model" {
  description = "faster-whisper model size used for voice queries."
  type        = string
  default     = "small"
}

variable "extra_environment" {
  description = "Additional environment variables for the container (never put secrets here)."
  type        = map(string)
  default     = {}
}
