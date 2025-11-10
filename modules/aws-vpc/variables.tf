locals {
  region           = "ap-northeast-2"
  azs              = ["ap-northeast-2a", "ap-northeast-2c"]
  cidr             = var.cidr
  public_subnets   = var.public_subnets
  private_subnets  = var.private_subnets
  database_subnets = var.database_subnets
  ssh_port         = 22
  any_port         = 0
  any_protocol     = "-1"
  tcp_protocol     = "tcp"
  icmp_protocol    = "icmp"
  all_network      = "0.0.0.0/0"
}

variable "cidr" {
  description = "VPC CIDR BLOCK"
  type        = string
}

variable "public_subnets" {
  description = "VPC Public Subnets"
  type        = list(any)
}

variable "private_subnets" {
  description = "VPC Private Subnets"
  type        = list(any)
}

variable "database_subnets" {
  description = "VPC Database Subnets"
  type        = list(any)
}

variable "environment" {
  description = "배포 환경 이름 (예: stage, prod)"
  type        = string
}


variable "vpc_id" {
  description = "The ID of the VPC where the VPN is deployed"
  type        = string
}

# variable "private_subnet_id" {
#   description = "The ID of the private subnet for VPN connections"
#   type        = string
# }

variable "server_certificate_arn" {
  description = "The ARN of the server certificate for the VPN"
  type        = string
}

variable "client_certificate_arn" {
  description = "The ARN of the client certificate for the VPN"
  type        = string
}
