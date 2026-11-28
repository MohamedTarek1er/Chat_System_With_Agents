variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
}

variable "private_subnet_ids" {
  description = "Subnets where the file system is reachable (one mount target each)."
  type        = list(string)
}

variable "efs_security_group_id" {
  description = "Security group attached to the mount targets."
  type        = string
}

variable "persistent_paths" {
  description = "Folders to keep: name => path inside the container. One access point is created per name."
  type        = map(string)
}

variable "posix_uid" {
  description = "User id that owns the files on the file system."
  type        = number
  default     = 1000
}

variable "posix_gid" {
  description = "Group id that owns the files on the file system."
  type        = number
  default     = 1000
}
