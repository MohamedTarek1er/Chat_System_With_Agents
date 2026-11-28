locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

module "network" {
  source = "./modules/network"

  name_prefix           = local.name_prefix
  vpc_cidr              = var.vpc_cidr
  availability_zones    = var.availability_zones
  public_subnet_cidrs   = var.public_subnet_cidrs
  private_subnet_cidrs  = var.private_subnet_cidrs
  container_port        = var.container_port
  allowed_ingress_cidrs = var.allowed_ingress_cidrs
}

module "registry" {
  source = "./modules/registry"

  name_prefix = local.name_prefix
}

module "storage" {
  source = "./modules/storage"

  name_prefix           = local.name_prefix
  private_subnet_ids    = module.network.private_subnet_ids
  efs_security_group_id = module.network.efs_security_group_id
  persistent_paths      = var.persistent_paths
}

module "service" {
  source = "./modules/service"

  name_prefix           = local.name_prefix
  aws_region            = var.aws_region
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  private_subnet_ids    = module.network.private_subnet_ids
  alb_security_group_id = module.network.alb_security_group_id
  app_security_group_id = module.network.app_security_group_id

  image_url                 = module.registry.repository_url
  image_tag                 = var.image_tag
  container_port            = var.container_port
  cpu                       = var.task_cpu
  memory                    = var.task_memory
  desired_count             = var.desired_count
  health_check_path         = var.health_check_path
  health_check_grace_period = var.health_check_grace_period
  alb_idle_timeout          = var.alb_idle_timeout
  certificate_arn           = var.certificate_arn
  log_retention_days        = var.log_retention_days

  llm_base_url      = var.llm_base_url
  llm_model         = var.llm_model
  whisper_model     = var.whisper_model
  extra_environment = var.extra_environment

  efs_file_system_id   = module.storage.file_system_id
  efs_file_system_arn  = module.storage.file_system_arn
  efs_access_point_ids = module.storage.access_point_ids
  persistent_paths     = var.persistent_paths

  # The file system must be mountable before the task starts.
  depends_on = [module.storage]
}
