variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
}

variable "aws_region" {
  description = "Region, used by the log driver."
  type        = string
}

variable "vpc_id" {
  description = "VPC of the load balancer target group."
  type        = string
}

variable "public_subnet_ids" {
  description = "Subnets of the load balancer."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Subnets of the application tasks."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group of the load balancer."
  type        = string
}

variable "app_security_group_id" {
  description = "Security group of the application tasks."
  type        = string
}

variable "image_url" {
  description = "ECR repository URL of the application image."
  type        = string
}

variable "image_tag" {
  description = "Image tag to run."
  type        = string
}

variable "container_port" {
  description = "Port the application listens on."
  type        = number
}

variable "cpu" {
  description = "Fargate CPU units."
  type        = number
}

variable "memory" {
  description = "Fargate memory in MiB."
  type        = number
}

variable "desired_count" {
  description = "Number of tasks."
  type        = number
}

variable "health_check_path" {
  description = "Path used by the load balancer health check."
  type        = string
}

variable "health_check_grace_period" {
  description = "Seconds before health checks can stop a new task."
  type        = number
}

variable "alb_idle_timeout" {
  description = "Load balancer idle timeout in seconds."
  type        = number
}

variable "certificate_arn" {
  description = "ACM certificate ARN; empty means HTTP only."
  type        = string
}

variable "log_retention_days" {
  description = "Days to keep logs."
  type        = number
}

variable "llm_base_url" {
  description = "Base URL of the LLM API."
  type        = string
}

variable "llm_model" {
  description = "LLM model name."
  type        = string
}

variable "whisper_model" {
  description = "faster-whisper model size."
  type        = string
}

variable "extra_environment" {
  description = "Extra, non-secret environment variables."
  type        = map(string)
}

variable "efs_file_system_id" {
  description = "ID of the shared file system."
  type        = string
}

variable "efs_file_system_arn" {
  description = "ARN of the shared file system."
  type        = string
}

variable "efs_access_point_ids" {
  description = "Access point IDs by folder name."
  type        = map(string)
}

variable "persistent_paths" {
  description = "Folder name => path inside the container."
  type        = map(string)
}
