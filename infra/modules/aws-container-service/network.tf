module "vpc" {
  #checkov:skip=CKV_TF_1:Módulo del registry fijado por versión; no admite hash de commit.
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = local.full_name
  cidr = var.vpc_cidr
  azs  = slice(data.aws_availability_zones.available.names, 0, local.azs_count)

  public_subnets  = [for i in range(local.azs_count) : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnets = [for i in range(local.azs_count) : cidrsubnet(var.vpc_cidr, 8, i + 10)]

  enable_nat_gateway     = true
  single_nat_gateway     = !var.high_availability # dev: 1 NAT (coste); prod: 1 por AZ (resiliencia)
  one_nat_gateway_per_az = var.high_availability

  enable_flow_log                      = true
  create_flow_log_cloudwatch_log_group = true
  create_flow_log_cloudwatch_iam_role  = true
  flow_log_max_aggregation_interval    = 60

  manage_default_security_group  = true
  default_security_group_ingress = []
  default_security_group_egress  = []

  tags = local.tags
}

resource "aws_security_group" "alb" {
  name_prefix = "${local.full_name}-alb-"
  description = "Ingreso publico al ALB"
  vpc_id      = module.vpc.vpc_id
  tags        = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  #checkov:skip=CKV_AWS_260:ALB público por diseño; el puerto 80 redirige a HTTPS si hay certificado.
  security_group_id = aws_security_group.alb.id
  description       = "HTTP publico (redirige a HTTPS si hay certificado)"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  count             = local.https_enabled ? 1 : 0
  security_group_id = aws_security_group.alb.id
  description       = "HTTPS publico"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_tasks" {
  security_group_id            = aws_security_group.alb.id
  description                  = "ALB hacia las tareas"
  referenced_security_group_id = aws_security_group.tasks.id
  from_port                    = var.container_port
  to_port                      = var.container_port
  ip_protocol                  = "tcp"
}

resource "aws_security_group" "tasks" {
  name_prefix = "${local.full_name}-tasks-"
  description = "Tareas ECS: solo aceptan trafico del ALB"
  vpc_id      = module.vpc.vpc_id
  tags        = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "tasks_from_alb" {
  security_group_id            = aws_security_group.tasks.id
  description                  = "Solo desde el ALB"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = var.container_port
  to_port                      = var.container_port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "tasks_https_out" {
  security_group_id = aws_security_group.tasks.id
  description       = "Salida HTTPS (ECR, X-Ray, CloudWatch, APIs externas)"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}
