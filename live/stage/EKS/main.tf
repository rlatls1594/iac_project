terraform {
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/eks-test/terraform.tfstate"
    region         = "ap-northeast-2"
    profile        = "admin_user"
    dynamodb_table = "myTerraform-bucket-lock-lake"
    encrypt        = true
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = "ap-northeast-2"
  profile = "admin_user"
}

# AWS EKS Cluster Data Source
data "aws_eks_cluster" "cluster" {
  name       = local.cluster_name
  depends_on = [module.eks] # 배포 완료 후 depends_on 삭제
}

# AWS EKS Cluster Auth Data Source
data "aws_eks_cluster_auth" "cluster" {
  name       = local.cluster_name
  depends_on = [module.eks] # 배포 완료 후 depends_on 삭제
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.cluster.endpoint
  token                  = data.aws_eks_cluster_auth.cluster.token
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
}

provider "helm" {
  kubernetes = {
    host                   = data.aws_eks_cluster.cluster.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.cluster.token
  }
}

data "aws_iam_user" "EKS_Admin_ID" {
  user_name = "admin"
}

module "eks" {
  source = "../../../modules/aws-eks"
  vpc_id = data.terraform_remote_state.vpc_remote_data.outputs.vpc_id
  private_subnets = [
    data.terraform_remote_state.vpc_remote_data.outputs.private_subnets[0],
    data.terraform_remote_state.vpc_remote_data.outputs.private_subnets[1]
  ]
  public_subnets    = data.terraform_remote_state.vpc_remote_data.outputs.public_subnets
  bastionhost_sg_id = data.terraform_remote_state.vpc_remote_data.outputs.bastionhost_sg_id
  cluster_name      = local.cluster_name
  cluster_version   = local.cluster_version
  cluster_admin     = data.aws_iam_user.EKS_Admin_ID.user_id
}

# # AWS Load Balancer Controller IRSA Configuration

# # 1. AWSLoadBalancerController Policy Create

data "local_file" "alb_controller_policy_json" {
  filename = "${path.module}/../../../iam_policy/AWSLoadBalancerControllerPolicy.json"
}

resource "aws_iam_policy" "alb_controller_policy" {
  name        = "AWSLoadBalancerControllerPolicy"
  description = "Policy to allow access to AWSLoadBalancerController"
  policy      = data.local_file.alb_controller_policy_json.content
}


# # --------------------------------------------------------------------------------
# # --------------------------------------------------------------------------------
# # --------------------------------------------------------------------------------


# # 2. AWSLoadBalancerController Role Create & Trust relationship / Policy Attachment 

data "template_file" "alb_controller_role_json" {
  template = file("${path.module}/../../../iam_role/AWSLoadBalancerControllerAssumeRole.json")
  vars = {
    account_id = data.aws_caller_identity.current.account_id
    region     = data.aws_region.current.name
    cluster_id = local.cluster_id
  }
}

resource "aws_iam_role" "alb_controller_role" {
  name               = "AWSLoadBalancerControllerRole"
  assume_role_policy = data.template_file.alb_controller_role_json.rendered
}

resource "aws_iam_role_policy_attachment" "alb_controller_policy_attachment" {
  policy_arn = aws_iam_policy.alb_controller_policy.arn
  role       = aws_iam_role.alb_controller_role.name
}


# # --------------------------------------------------------------------------------
# # --------------------------------------------------------------------------------
# # --------------------------------------------------------------------------------


# # 3. AWSLoadBalancerController Install ( Helm Install )

# Service Account for AWS Load Balancer Controller
resource "kubernetes_service_account" "alb_controller_sa" {
  metadata {
    name      = "aws-load-balancer-controller"
    namespace = "kube-system"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.alb_controller_role.arn
    }
  }
}

# Helm Release for AWS Load Balancer Controller
resource "helm_release" "lb_controller" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"

  # Values.yml 직접 정의
  values = [
    <<EOF
    serviceAccount:
      create: false
      name: aws-load-balancer-controller
    clusterName: ${local.cluster_name}
    region: ${data.aws_region.current.name}
    vpcId: ${data.terraform_remote_state.vpc_remote_data.outputs.vpc_id}
    EOF
  ]
}

# # --------------------------------------------------------------------------------
# # Route53(ExternalDNS) IRSA Configuration

# # 1. ExternalDNS Policy Create

data "local_file" "externalDNS_policy_json" {
  filename = "${path.module}/../../../iam_policy/ExternalDNSPolicy.json"
}

resource "aws_iam_policy" "externalDNS_policy" {
  name        = "ExternalDNSRoute53AccessPolicy"
  description = "Policy to allow access to Route53 Hosting Area"
  policy      = data.local_file.externalDNS_policy_json.content
}

# # 2. ExternalDNS Role Create & Trust relationship / Policy Attachment 

data "template_file" "externalDNS_role_json" {
  template = file("${path.module}/../../../iam_role/ExternalDNSAssumeRole.json")
  vars = {
    account_id = data.aws_caller_identity.current.account_id
    region     = data.aws_region.current.name
    cluster_id = local.cluster_id
  }
}

resource "aws_iam_role" "externalDNS_role" {
  name               = "ExternalDNSRole"
  assume_role_policy = data.template_file.externalDNS_role_json.rendered
}

resource "aws_iam_role_policy_attachment" "externalDNS_policy_attachment" {
  policy_arn = aws_iam_policy.externalDNS_policy.arn
  role       = aws_iam_role.externalDNS_role.name
}
# # 3. ExternalDNS Install ( Helm Install )

# Kubernetes Service Account for ExternalDNS
resource "kubernetes_service_account" "externalDNS_sa" {
  metadata {
    name      = "external-dns"
    namespace = "kube-system"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.externalDNS_role.arn
    }
  }
}

# Helm Release for ExternalDNS
resource "helm_release" "external_dns" {
  name       = "external-dns"
  repository = "https://kubernetes-sigs.github.io/external-dns"
  chart      = "external-dns"
  namespace  = "kube-system"

  # Set을 활용한 Values.yml 정의
  set = [{
    name  = "serviceAccount.create"
    value = "false"
    },
    {
      name  = "serviceAccount.create"
      value = "false"
    },
    {
      name  = "serviceAccount.name"
      value = "external-dns"
    },
    {
      name  = "aws.region"
      value = "ap-northeast-2"
    },
    {
      name  = "domainFilters[0]"
      value = "withgod.click" # 본인 Domain Name으로 변경!
    },
    {
      name  = "policy"
      value = "sync"
    },
    {
      name  = "rbac.create"
      value = "true"
    }
  ]
}

# # # ================================================================================
# # # AutoScaling Group IRSA Configuration

# # # 1. Cluster AutoScaler Policy Create

# data "local_file" "clusterautoscaler_policy_json" {
#   filename = "${path.module}/iam_policy/ClusterAutoScalerPolicy.json"
# }

# resource "aws_iam_policy" "clusterautoscaler_policy" {
#   name        = "ClusterAutoscalerPolicy"
#   description = "Policy to allow access to AutoScalingGroup"
#   policy      = data.local_file.clusterautoscaler_policy_json.content
# }

# # # 2. Cluster AutoScaler Role Create & Trust relationship / Policy Attachment 

# data "template_file" "clusterautoscaler_role_json" {
#   template = file("${path.module}/../../iam_role/ClusterAutoScalerAssumeRole.json")
#   vars = {
#     account_id = data.aws_caller_identity.current.account_id
#     region     = data.aws_region.current.name
#     cluster_id = local.cluster_id
#   }
# }

# resource "aws_iam_role" "clusterautoscaler_role" {
#   name               = "ClusterAutoscalerRole"
#   assume_role_policy = data.template_file.clusterautoscaler_role_json.rendered
# }

# resource "aws_iam_role_policy_attachment" "clusterautoscaler_policy_attachment" {
#   policy_arn = aws_iam_policy.clusterautoscaler_policy.arn
#   role       = aws_iam_role.clusterautoscaler_role.name
# }

# # # 3. Cluster AutoScaler Install ( Helm Install )

# # Kubernetes Service Account for cluster_autoscaler
# resource "kubernetes_service_account" "cluster_autoscaler_sa" {
#   metadata {
#     name      = "cluster-autoscaler"
#     namespace = "kube-system"
#     annotations = {
#       "eks.amazonaws.com/role-arn" = aws_iam_role.clusterautoscaler_role.arn
#     }
#   }
# }

# # # Helm Release for Cluster Autoscaler 
# # # For Kubernetes 1.24.X: Use Cluster Autoscaler chart version 9.25.0+.
# # # For Kubernetes 1.26.X: Use Cluster Autoscaler chart version 9.28.0+.
# # # For Kubernetes 1.27.X: Use Cluster Autoscaler chart version 9.29.0+.
# # # For Kubernetes 1.29.X: Use Cluster Autoscaler chart version 9.35.0+.

# resource "helm_release" "cluster_autoscaler" {
#   name       = "cluster-autoscaler"
#   namespace  = "kube-system"
#   chart      = "cluster-autoscaler"
#   repository = "https://kubernetes.github.io/autoscaler"
#   version    = "9.35.0"

#   set = [{
#     name  = "autoDiscovery.clusterName"
#     value = local.cluster_name
#     },
#     {
#       name  = "awsRegion"
#       value = data.aws_region.current.name
#     },
#     {
#       name  = "rbac.serviceAccount.create"
#       value = "false"
#     },
#     {
#       name  = "rbac.serviceAccount.name"
#       value = kubernetes_service_account.cluster_autoscaler_sa.metadata[0].name
#     },
#     {
#       name  = "rbac.serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
#       value = aws_iam_role.clusterautoscaler_role.arn
#     }
#   ]
# }


# resource "aws_iam_role" "django_irsa" {
#   name = "django-app-secret-access-role"

#   assume_role_policy = data.aws_iam_policy_document.irsa_assume.json
# }

# data "aws_iam_policy_document" "irsa_assume" {
#   statement {
#     actions = ["sts:AssumeRoleWithWebIdentity"]

#     principals {
#       type        = "Federated"
#       identifiers = [module.eks.oidc_provider_arn]
#     }

#     condition {
#       test     = "StringEquals"
#       variable = "${replace(module.eks.cluster_oidc_issuer_url, "https://", "")}:sub"
#       values   = ["system:serviceaccount:board:secret-access"]
#     }
#   }
# }

# resource "aws_iam_role_policy_attachment" "django_secret_attach" {
#   role       = aws_iam_role.django_irsa.name
#   policy_arn = aws_iam_policy.secret_read.arn
# }



# data "aws_iam_policy_document" "secret_read" {
#   statement {
#     actions   = ["secretsmanager:GetSecretValue"]
#     resources = ["arn:aws:secretsmanager:ap-northeast-2:914296864199:secret:django-app-secrets*"]
#   }
# }

# resource "aws_iam_policy" "secret_read" {
#   name   = "django-app-secrets-read"
#   policy = data.aws_iam_policy_document.secret_read.json
# }

# module "irsa_secret_access" {
#   source      = "../../../modules/aws-sm"
#   role_name   = "django-app-secret-access-role"
#   attach_policies = [aws_iam_policy.secret_read.arn]

#   oidc_providers = {
#     my_eks = module.eks.oidc_provider_arn
#   }

#   oidc_fully_qualified_subjects = [
#     "system:serviceaccount:board:secret-access"
#   ]
# }
