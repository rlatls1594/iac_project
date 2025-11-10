variable "environment" {
  description = "Environment name (e.g. dev, stage, prod)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_username" {
  description = "Master username"
  type        = string
}

variable "db_password" {
  description = "Master password"
  type        = string
  sensitive   = true
}

variable "db_port" {
  description = "Database port"
  type        = number
  default     = 3306
}

variable "engine" {
  description = "Database engine type"
  type        = string
  default     = "mysql"
}

variable "engine_version" {
  description = "Engine version"
  type        = string
  default     = "8.0"
}

variable "instance_class" {
  description = "Instance type for DB"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Storage (GB)"
  type        = number
  default     = 5
}

variable "multi_az" {
  description = "Enable Multi-AZ?"
  type        = bool
  default     = false
}

variable "iam_auth" {
  description = "Enable IAM DB authentication?"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on destroy?"
  type        = bool
  default     = true
}

variable "family" {
  description = "Parameter group family"
  type        = string
  default     = "mysql8.0"
}

variable "major_engine_version" {
  description = "Major engine version"
  type        = string
  default     = "8.0"
}

variable "parameters" {
  description = "List of parameter overrides"
  type        = list(map(string))
  default = [
    { name = "character_set_client", value = "utf8mb4" },
    { name = "character_set_server", value = "utf8mb4" }
  ]
}

variable "db_subnet_group_name" {
  description = "RDS DB subnet group name"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for DB"
  type        = list(string)
}

variable "allowed_cidrs" {
  description = "List of CIDRs allowed to connect to DB"
  type        = list(string)
  default     = ["192.168.0.0/16"]
}

variable "tags" {
  description = "Common tags for resources"
  type        = map(string)
  default     = {}
}
