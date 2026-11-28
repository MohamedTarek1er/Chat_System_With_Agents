variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones, one per subnet."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks of the public subnets."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks of the private subnets."
  type        = list(string)
}

variable "container_port" {
  description = "Port the application listens on."
  type        = number
}

variable "allowed_ingress_cidrs" {
  description = "Networks allowed to reach the load balancer."
  type        = list(string)
}
