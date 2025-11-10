terraform {
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/eks/terraform.tfstate"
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

data "aws_iam_user" "EKS_Admin_ID" {
  user_name = "admin"
}

module "eks" {
  source = "../../../modules/aws-eks"
  vpc_id = data.terraform_remote_state.vpc_remote_data.outputs.vpc_id
  private_subnets   = [ 
    data.terraform_remote_state.vpc_remote_data.outputs.private_subnets[0], 
    data.terraform_remote_state.vpc_remote_data.outputs.private_subnets[1] 
    ]
  public_subnets    = data.terraform_remote_state.vpc_remote_data.outputs.public_subnets
  bastionhost_sg_id = data.terraform_remote_state.vpc_remote_data.outputs.bastionhost_sg_id
  cluster_name      = "my-eks-"
  cluster_version   = "1.31" #1.31은 2025년 11월 26일 standard support 종료되어 extended support로 전환됨, extended support로 전환될 경우 비용이 많이 발생하기 때문에 주의
  cluster_admin     = data.aws_iam_user.EKS_Admin_ID.user_id
}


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
