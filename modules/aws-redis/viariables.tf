# variables.tf

variable "name" {
  description = "Name for the resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where resources will be created"
  type        = string
}

variable "allowed_cidr_blocks" {
  description = "Allowed CIDR blocks for Redis security group"
  type        = list(string)
}

variable "subnet_ids" {
  description = "List of subnet IDs for Redis subnet group"
  type        = list(string)
}

variable "tags" {
  description = "Tags to be applied to the resources"
  type        = map(string)
  default     = {}
}

variable "engine_version" {
  description = "Redis engine version"
  type        = string
  default     = "6.x"
}

variable "node_type" {
  description = "Redis node type"
  type        = string
  default     = "cache.t3.micro"
}

variable "num_cache_clusters" {
  description = "Number of cache clusters for Redis"
  type        = number
  default     = 2
}

variable "parameter_group_name" {
  description = "Redis parameter group name"
  type        = string
}

variable "automatic_failover_enabled" {
  description = "Enable automatic failover for Redis replication group"
  type        = bool
  default     = true
}

variable "multi_az_enabled" {
  description = "Enable Multi-AZ for Redis replication group"
  type        = bool
  default     = true
}

variable "transit_encryption_enabled" {
  description = "Enable transit encryption for Redis"
  type        = bool
  default     = false
}

variable "at_rest_encryption_enabled" {
  description = "Enable at rest encryption for Redis"
  type        = bool
  default     = false
}
