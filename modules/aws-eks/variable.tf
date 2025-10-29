locals {
  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version
  cluster_admin   = var.cluster_admin
  tags = {
    cluster_name = var.cluster_name
  }
}

variable "cluster_name" {
  description = "EKS Cluster Name"
  type        = string
}

variable "cluster_version" {
  description = "EKS Cluster Version"
  type        = string
}

variable "cluster_admin" {
  description = "Cluster Admin IAM User Account ID"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the EKS cluster"
  type        = string
}

variable "public_subnets" {
  description = "List of public subnet IDs for worker nodes and cluster networking"
  type        = list(string)
}

variable "private_subnets" {
  description = "List of private subnet IDs for worker nodes and cluster networking"
  type        = list(string)
}

variable "bastionhost_sg_id" {
  description = "Security Group ID of Bastion Host (used for EKS API and node SSH access)"
  type        = string
}