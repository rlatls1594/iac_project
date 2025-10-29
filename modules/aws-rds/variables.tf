variable "identifier" {
  description = "RDS instance identifier"
  type        = string
}

variable "engine" {
  description = "RDS engine type"
  type        = string
  default     = "mysql"
}

variable "engine_version" {
  description = "RDS engine version"
  type        = string
  default     = "5.7"
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 5
}

variable "multi_az" {
  description = "Multi-AZ deployment"
  type        = bool
  default     = false
}

# DB 계정 정보
variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_username" {
  description = "Database username"
  type        = string
}

variable "db_password" {
  description = "Database password"
  type        = string
}

variable "db_port" {
  description = "Database port"
  type        = number
  default     = 3306
}

# 네트워크
variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "db_subnet_group_name" {
  description = "DB subnet group name"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for DB"
  type        = list(string)
}

variable "vpc_security_group_ids" {
  description = "VPC security group IDs"
  type        = list(string)
}

# Parameter & Option Group
variable "family" {
  description = "DB parameter group family"
  type        = string
}

variable "parameters" {
  description = "DB parameters"
  type        = list(object({ name = string, value = string }))
}

variable "major_engine_version" {
  description = "Major engine version"
  type        = string
}

# 태그
variable "tags" {
  description = "Tags for DB"
  type        = map(string)
  default     = {}
}

# 삭제 시 최종 스냅샷 여부
variable "skip_final_snapshot" {
  description = "RDS 삭제 시 final snapshot 생성 여부"
  type        = bool
  default     = false
}

# IAM DB 인증 사용 여부
variable "iam_database_authentication_enabled" {
  description = "IAM DB 인증 사용 여부"
  type        = bool
  default     = true
}

variable "environment" {
  description = "환경 이름 (stage/prod)"
  type        = string
}