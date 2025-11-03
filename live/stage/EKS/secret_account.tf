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
#   source      = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
#   role_name   = "django-app-secret-access-role"
#   attach_policies = [aws_iam_policy.secret_read.arn]

#   oidc_providers = {
#     my_eks = module.eks.oidc_provider_arn
#   }

#   oidc_fully_qualified_subjects = [
#     "system:serviceaccount:board:secret-access"
#   ]
# }
