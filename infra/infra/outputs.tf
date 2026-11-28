output "application_url" {
  description = "Address of the application (HTTPS when a certificate is configured)."
  value       = "${var.certificate_arn != "" ? "https" : "http"}://${module.service.alb_dns_name}"
}

output "ecr_repository_url" {
  description = "Where to push the application image."
  value       = module.registry.repository_url
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster."
  value       = module.service.cluster_name
}

output "ecs_service_name" {
  description = "Name of the ECS service."
  value       = module.service.service_name
}

output "efs_file_system_id" {
  description = "Shared file system holding the vector database, uploads and reports."
  value       = module.storage.file_system_id
}

output "log_group_name" {
  description = "CloudWatch log group of the application."
  value       = module.service.log_group_name
}

output "llm_secret_arn" {
  description = "Secrets Manager entry that must hold the LLM API key (set its value outside Terraform)."
  value       = module.service.llm_secret_arn
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.network.vpc_id
}
