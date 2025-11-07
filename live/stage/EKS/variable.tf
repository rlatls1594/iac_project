locals {
  #   region           = "ap-northeast-2"
  #   azs              = ["ap-northeast-2a", "ap-northeast-2c"]
  #   cidr             = "192.168.0.0/16"
  #   public_subnets   = ["192.168.1.0/24", "192.168.2.0/24"]
  #   private_subnets  = ["192.168.10.0/24", "192.168.20.0/24"]
  #   database_subnets = ["192.168.30.0/24", "192.168.40.0/24"]
  #   db_port          = 3306
  #   ssh_port         = 22
  #   any_port         = 0
  #   any_protocol     = "-1"
  #   tcp_protocol     = "tcp"
  #   icmp_protocol    = "icmp"
  #   all_network      = "0.0.0.0/0"

  cluster_name    = "my-eks-test"
  cluster_version = "1.31"
  cluster_admin   = data.aws_iam_user.EKS_Admin_ID.user_id

  # EKS Cluster OIDC 추출 
  oidc_url           = data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer
  cluster_id_matches = regex(".*id/(.+)$", local.oidc_url)
  cluster_id         = length(local.cluster_id_matches) > 0 ? local.cluster_id_matches[0] : ""

  #   db_name     = "django_db"
  #   db_username = "admin"
  #   db_password = "RDSterraform123!"

  tags = {
    cluster_name = "my-eks-test"
  }
}