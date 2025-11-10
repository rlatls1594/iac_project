# Terraform EKS Module DOCS : https://registry.terraform.io/modules/terraform-aws-modules/eks/aws/latest
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  # EKS Cluster Setting
  cluster_name    = local.cluster_name
  cluster_version = local.cluster_version
  vpc_id          = var.vpc_id
  subnet_ids      = var.private_subnets

  # OIDC(OpenID Connect) 구성 
  enable_irsa = true

  # EKS Worker Node 정의 ( ManagedNode방식 / Launch Template 자동 구성 )
  eks_managed_node_groups = {
    EKS_Worker_Node = {
      instance_types = ["t3.medium"]
      min_size       = 3
      max_size       = 5
      desired_size   = 4
    }
  }

  # public-subnet(bastion)과 API와 통신하기 위해 설정(443)
  cluster_endpoint_public_access = true

  # K8s ConfigMap Object "aws_auth" 구성
  enable_cluster_creator_admin_permissions = true
  
  cluster_security_group_additional_rules = {
    bastion_to_api = {
      description              = "Bastion to EKS API"
      type                     = "ingress"
      protocol                 = "tcp"
      from_port                = 443
      to_port                  = 443
      source_security_group_id = var.bastionhost_sg_id
    }
  }

  node_security_group_additional_rules = {
    ssh_from_bastion = {
      description              = "Bastion to nodes (SSH)"
      type                     = "ingress"
      protocol                 = "tcp"
      from_port                = 22
      to_port                  = 22
      source_security_group_id = var.bastionhost_sg_id
    }
}
}

// Private Subnet Tag ( AWS Load Balancer Controller Tag / internal )
resource "aws_ec2_tag" "private_subnet_tag" {
  for_each    = { for idx, subnet in var.private_subnets : idx => subnet }
  resource_id = each.value
  key         = "kubernetes.io/role/internal-elb"
  value       = "1"
}

// Public Subnet Tag (AWS Load Balancer Controller Tag / internet-facing)
resource "aws_ec2_tag" "public_subnet_tag" {
  for_each    = { for idx, subnet in var.public_subnets : idx => subnet }
  resource_id = each.value
  key         = "kubernetes.io/role/elb"
  value       = "1"
}

/* 
  # Kubernetes 추가 Provider
  EKS Cluster 구성 후 초기 구성 작업을 수행하기 위한 Terraform Kubernetes Provider 설정 
  생성 된 EKS Cluster의 EndPoint 주소 및 인증정보등을 DataSource로 정의 후 Provider 설정 정보로 입력
 */

# AWS EKS Cluster Data Source
data "aws_eks_cluster" "cluster" {
  name       = module.eks.cluster_name
  depends_on = [ module.eks ]
}

# AWS EKS Cluster Auth Data Source
data "aws_eks_cluster_auth" "cluster" {
  name       = module.eks.cluster_name
  depends_on = [ module.eks ]
}

# AWS EKS Cluster DataSource DOCS 
# - aws_eks_cluster      : https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/eks_cluster.html
# - aws_eks_cluster_auth : https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/eks_cluster_auth

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority.0.data)
  token                  = data.aws_eks_cluster_auth.cluster.token
}
