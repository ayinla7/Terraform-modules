locals {
  name = "${var.project}-${var.environment}"
}

data "aws_caller_identity" "current" {}

# Latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

module "vpc" {
  source = "./modules/vpc"

  name     = local.name
  vpc_cidr = "10.0.0.0/16"

  public_subnets = {
    "${var.region}a" = "10.0.1.0/24"
    "${var.region}b" = "10.0.2.0/24"
  }

  private_subnets = {
    "${var.region}a" = "10.0.11.0/24"
    "${var.region}b" = "10.0.12.0/24"
  }
}

module "web_sg" {
  source = "./modules/security-group"

  name   = "${local.name}-web-sg"
  vpc_id = module.vpc.vpc_id

  ingress_rules = merge(
    {
      http  = { port = 80, cidr = "0.0.0.0/0" }
      https = { port = 443, cidr = "0.0.0.0/0" }
    },
    { for cidr in var.allowed_ssh_cidrs : "ssh-${cidr}" => { port = 22, cidr = cidr } }
  )
}

module "ec2" {
  source = "./modules/ec2"

  name               = "${local.name}-web"
  ami_id             = data.aws_ssm_parameter.al2023.value
  instance_type      = var.instance_type
  subnet_id          = module.vpc.public_subnet_ids[0]
  security_group_ids = [module.web_sg.security_group_id]
  key_name           = var.key_name
}

module "s3" {
  source = "./modules/s3"

  # Bucket names must be globally unique
  bucket_name = "${local.name}-${data.aws_caller_identity.current.account_id}-${var.region}"
}
