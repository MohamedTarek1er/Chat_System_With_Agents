variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
}

variable "keep_last_images" {
  description = "Number of images kept in the repository."
  type        = number
  default     = 10
}
