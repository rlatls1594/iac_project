module "security_group" {
  source          = "terraform-aws-modules/security-group/aws"
  version         = "5.1.0"

  name            = var.sg_name
  description     = var.sg_description
  vpc_id          = var.vpc_id
  use_name_prefix = false

  ingress_with_cidr_blocks = [
    for rule in var.ingress_rules : {
      from_port   = rule.from_port
      to_port     = rule.to_port
      protocol    = rule.protocol
      description = rule.description
      cidr_blocks = rule.cidr_block
    }
  ]

  egress_with_cidr_blocks = [
    for rule in var.egress_rules : {
      from_port   = rule.from_port
      to_port     = rule.to_port
      protocol    = rule.protocol
      description = rule.description
      cidr_blocks = rule.cidr_block
    }
  ]
}
