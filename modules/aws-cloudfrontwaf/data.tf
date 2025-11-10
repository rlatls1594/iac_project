# Helm Ingress Controller가 만든 ALB 조회
data "aws_lb" "helm_alb" {
  name = var.alb_origin_name
}
