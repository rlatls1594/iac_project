terraform {
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/eks-test/terraform.tfstate"
    region         = "ap-northeast-2"
    profile        = "admin_user"
    dynamodb_table = "myTerraform-bucket-lock-lake"
    encrypt        = true
  }

  required_version = ">=1.8.0"

  required_providers {
    aws        = { source = "hashicorp/aws", version = "~> 5.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 2.38.0" } # needs kubernetes_manifest
    http       = { source = "hashicorp/http", version = "~> 3.4" }
    kubectl = { source  = "alekc/kubectl", version = "~> 2.0" }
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

provider "kubectl" {
  host                   = data.aws_eks_cluster.cluster.endpoint
  token                  = data.aws_eks_cluster_auth.cluster.token
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
  load_config_file       = false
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

# # helm-test namespace create

resource "kubernetes_manifest" "helm_test_namespace" {
  manifest = {
    apiVersion = "v1"
    kind       = "Namespace"
    metadata = {
      name = "helm-test"
    }
  }

  depends_on = [module.eks]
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
# # # secret role Configuration

# # 1. secret-read-policy Policy Create

data "local_file" "secret_read_policy_json" {
  filename = "${path.module}/../../../iam_policy/secret-read-policy.json"
}

resource "aws_iam_policy" "secret_read_policy" {
  name        = "django-secret-read"
  description = "policy to allow access to read secrets"
  policy      = data.local_file.secret_read_policy_json.content
}

# # 2. eks-secret-access-role Create & Trust relationship / Policy Attachment 

data "template_file" "eks_secret_access_role_json" {
  template = file("${path.module}/../../../iam_role/EKSSecretAccessRoleAssumeRole.json")
  vars = {
    account_id = data.aws_caller_identity.current.account_id
    region     = data.aws_region.current.name
    cluster_id = local.cluster_id
  }
}

resource "aws_iam_role" "eks_secret_access_role" {
  name               = "eks-secret-access-role"
  assume_role_policy = data.template_file.eks_secret_access_role_json.rendered
}

resource "aws_iam_role_policy_attachment" "eks_secret_access_role_policy_attachment" {
  policy_arn = aws_iam_policy.secret_read_policy.arn
  role       = aws_iam_role.eks_secret_access_role.name
}


# # # ================================================================================
# # # CloudFront IAM Role & Policy

data "local_file" "cloudfront_policy_json" {
  filename = "${path.module}/../../../iam_policy/CloudFrontPolicy.json"
}

resource "aws_iam_policy" "cloudfront_policy" {
  name        = "CloudFrontPolicy"
  description = "Policy for CloudFront management"
  policy      = data.local_file.cloudfront_policy_json.content
}

data "template_file" "cloudfront_role_json" {
  template = file("${path.module}/../../../iam_role/CloudFrontAssumeRole.json")
}

resource "aws_iam_role" "cloudfront_role" {
  name               = "CloudFrontAssumeRole"
  assume_role_policy = data.template_file.cloudfront_role_json.rendered
}

resource "aws_iam_role_policy_attachment" "cloudfront_policy_attach" {
  policy_arn = aws_iam_policy.cloudfront_policy.arn
  role       = aws_iam_role.cloudfront_role.name
}


# # # ================================================================================
# # # WAFv2 IAM Role & Policy

data "local_file" "wafv2_policy_json" {
  filename = "${path.module}/../../../iam_policy/Wafv2Policy.json"
}

resource "aws_iam_policy" "wafv2_policy" {
  name        = "Wafv2Policy"
  description = "Policy for AWS WAFv2 management"
  policy      = data.local_file.wafv2_policy_json.content
}

data "template_file" "wafv2_role_json" {
  template = file("${path.module}/../../../iam_role/Wafv2AssumeRole.json")
}

resource "aws_iam_role" "wafv2_role" {
  name               = "Wafv2AssumeRole"
  assume_role_policy = data.template_file.wafv2_role_json.rendered
}

resource "aws_iam_role_policy_attachment" "wafv2_policy_attach" {
  policy_arn = aws_iam_policy.wafv2_policy.arn
  role       = aws_iam_role.wafv2_role.name
}


# # # ================================================================================
# # # Route53 IAM Role & Policy

data "local_file" "route53_policy_json" {
  filename = "${path.module}/../../../iam_policy/Route53Policy.json"
}

resource "aws_iam_policy" "route53_policy" {
  name        = "Route53Policy"
  description = "Policy for Route53 DNS and Hosted Zone management"
  policy      = data.local_file.route53_policy_json.content
}

data "template_file" "route53_role_json" {
  template = file("${path.module}/../../../iam_role/Route53AssumeRole.json")
}

resource "aws_iam_role" "route53_role" {
  name               = "Route53AssumeRole"
  assume_role_policy = data.template_file.route53_role_json.rendered
}

resource "aws_iam_role_policy_attachment" "route53_policy_attach" {
  policy_arn = aws_iam_policy.route53_policy.arn
  role       = aws_iam_role.route53_role.name
}


# # # ================================================================================
# # # ACM IAM Role & Policy

data "local_file" "acm_policy_json" {
  filename = "${path.module}/../../../iam_policy/ACMPolicy.json"
}

resource "aws_iam_policy" "acm_policy" {
  name        = "ACMPolicy"
  description = "Policy for ACM certificate management"
  policy      = data.local_file.acm_policy_json.content
}

data "template_file" "acm_role_json" {
  template = file("${path.module}/../../../iam_role/ACMAssumeRole.json")
}

resource "aws_iam_role" "acm_role" {
  name               = "ACMAssumeRole"
  assume_role_policy = data.template_file.acm_role_json.rendered
}

resource "aws_iam_role_policy_attachment" "acm_policy_attach" {
  policy_arn = aws_iam_policy.acm_policy.arn
  role       = aws_iam_role.acm_role.name
}


# # # ================================================================================
# # # secret access service account

# # Kubernetes Service Account for secret-access
resource "kubernetes_service_account" "secret-access_sa" {
  metadata {
    name      = "secret-access"
    namespace = "helm-test"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.eks_secret_access_role.arn
    }
  }

  depends_on = [
    module.eks,
    kubernetes_manifest.helm_test_namespace,
    aws_iam_role.eks_secret_access_role
  ]
}

# # # ================================================================================
# # # Secret Store CRD CSI Configuration

resource "helm_release" "csi_secrets_store" {
  name             = "csi-secrets-store"
  repository       = "https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts"
  chart            = "secrets-store-csi-driver"
  namespace        = "kube-system"
  create_namespace = false
  wait             = true
  
  set = [
    {
      name  = "syncSecret.enabled"
      value = "true"
    }
  ]
  
}

# # # ================================================================================
# # # AWS Provder installation

data "local_file" "aws_provider_sa" {
  filename = "${path.module}/../../../aws-provider-manifests/00-sa.yaml"
}


resource "kubectl_manifest" "aws_provider_sa" {
  yaml_body  = data.local_file.aws_provider_sa.content
  depends_on = [helm_release.csi_secrets_store]
}

#####

data "local_file" "aws_provider_cr" {
  filename = "${path.module}/../../../aws-provider-manifests/10-clusterrole.yaml"
}

resource "kubectl_manifest" "aws_provider_cr" {
  yaml_body  = data.local_file.aws_provider_cr.content
  depends_on = [helm_release.csi_secrets_store]
}

#####

data "local_file" "aws_provider_crb" {
  filename = "${path.module}/../../../aws-provider-manifests/11-clusterrolebinding.yaml"
}

resource "kubectl_manifest" "aws_provider_crb" {
  yaml_body = data.local_file.aws_provider_crb.content
  depends_on = [
    helm_release.csi_secrets_store,
    kubectl_manifest.aws_provider_sa,
    kubectl_manifest.aws_provider_cr,
  ]
}

####
data "local_file" "aws_provider_ds" {
  filename = "${path.module}/../../../aws-provider-manifests/20-daemonset.yaml"
}

resource "kubectl_manifest" "aws_provider_ds" {
  yaml_body = data.local_file.aws_provider_ds.content
  depends_on = [
    helm_release.csi_secrets_store,
    kubectl_manifest.aws_provider_sa,
    kubectl_manifest.aws_provider_cr,
    kubectl_manifest.aws_provider_crb,
  ]
}

# # # # ================================================================================
# # # # secretproviderclass configuration

###version 1##################

# resource "kubectl_manifest" "django_app_secretproviderclass" {
#   yaml_body = <<-YAML
# apiVersion: secrets-store.csi.x-k8s.io/v1
# kind: SecretProviderClass
# metadata:
#   name: django-settings-secrets
#   namespace: helm-test
# spec:
#   provider: aws
#   parameters:
#     region: ap-northeast-2
#     objects: |
#       - objectName: "django-settings-secrets"
#         objectType: "secretsmanager"
#         # objectStage: "AWSCURRENT"   # optional
#         jmesPath:
#           - path: SECRET_KEY
#             objectAlias: django_secret_key
#           - path: DB_NAME
#             objectAlias: db_name
#           - path: DB_USER
#             objectAlias: db_user
#           - path: DB_PASSWORD
#             objectAlias: db_password
#           - path: DB_HOST
#             objectAlias: db_host
#           - path: DB_PORT
#             objectAlias: db_port
#           - path: AWS_ACCESS_KEY_ID
#             objectAlias: aws_access_key_id
#           - path: AWS_SECRET_ACCESS_KEY
#             objectAlias: aws_secret_access_key
#           - path: EMAIL_HOST_USER
#             objectAlias: email_host_user
#           - path: EMAIL_HOST_PASSWORD
#             objectAlias: email_host_password
#           - path: REDIS_HOST
#             objectAlias: redis_host
#   # If you want a Kubernetes Secret mirrored (optional):
#   # secretObjects:
#   #   - secretName: django-app-secret-k8s
#   #     type: Opaque
#   #     data:
#   #       - objectName: django_secret_key
#   #         key: SECRET_KEY
#   #       - objectName: db_name
#   #         key: DB_NAME
#   YAML

#   depends_on = [
#     module.eks,
#     kubernetes_manifest.helm_test_namespace,       # if you manage the ns via kubectl_manifest
#     helm_release.csi_secrets_store,             # CRDs/driver from Helm
#     # swap this to your new provider resources if you stopped using the old installer:
#     kubectl_manifest.aws_provider_ds           # or whatever you named SA/CR/CRB/DS
#   ]
# }

######Version 1 end#######



###version 2##################
resource "kubectl_manifest" "django_app_secretproviderclass" {
  yaml_body = <<-YAML
apiVersion: secrets-store.csi.x-k8s.io/v1
kind: SecretProviderClass
metadata:
  name: django-settings-secrets
  namespace: helm-test
spec:
  provider: aws
  parameters:
    region: ap-northeast-2
    objects: |
      - objectName: "django-settings-secrets"
        objectType: "secretsmanager"
        objectStage: "AWSCURRENT"
        jmesPath:
          - path: DJANGO_SECRET_KEY
            objectAlias: DJANGO_SECRET_KEY
          - path: DB_NAME
            objectAlias: DB_NAME
          - path: DB_USER
            objectAlias: DB_USER
          - path: DB_PASSWORD
            objectAlias: DB_PASSWORD
          - path: DB_HOST
            objectAlias: DB_HOST
          - path: DB_PORT
            objectAlias: DB_PORT
          - path: AWS_ACCESS_KEY_ID
            objectAlias: AWS_ACCESS_KEY_ID
          - path: AWS_SECRET_ACCESS_KEY
            objectAlias: AWS_SECRET_ACCESS_KEY
          - path: EMAIL_HOST_USER
            objectAlias: EMAIL_HOST_USER
          - path: EMAIL_HOST_PASSWORD
            objectAlias: EMAIL_HOST_PASSWORD
          - path: REDIS_HOST
            objectAlias: REDIS_HOST

  # Optional — mirror objects into a Kubernetes Secret
  secretObjects:
    - secretName: django-settings-secrets
      type: Opaque
      data:
        - key: DJANGO_SECRET_KEY
          objectName: DJANGO_SECRET_KEY
        - key: DB_NAME
          objectName: DB_NAME
        - key: DB_USER
          objectName: DB_USER
        - key: DB_PASSWORD
          objectName: DB_PASSWORD
        - key: DB_HOST
          objectName: DB_HOST
        - key: DB_PORT
          objectName: DB_PORT
        - key: AWS_ACCESS_KEY_ID
          objectName: AWS_ACCESS_KEY_ID
        - key: AWS_SECRET_ACCESS_KEY
          objectName: AWS_SECRET_ACCESS_KEY
        - key: EMAIL_HOST_USER
          objectName: EMAIL_HOST_USER
        - key: EMAIL_HOST_PASSWORD
          objectName: EMAIL_HOST_PASSWORD
        - key: REDIS_HOST
          objectName: REDIS_HOST
YAML

  depends_on = [
    module.eks,
    kubernetes_manifest.helm_test_namespace,       # if you manage the ns via kubectl_manifest
    helm_release.csi_secrets_store,             # CRDs/driver from Helm
    # swap this to your new provider resources if you stopped using the old installer:
    kubectl_manifest.aws_provider_ds           # or whatever you named SA/CR/CRB/DS
  ]
}

######Version 2 end#######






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
