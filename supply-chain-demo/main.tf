module "label" {
  source = "github.com/cloudposse/terraform-null-label?ref=0.25.0"

  namespace   = "acme"
  stage       = "demo"
  name        = var.name
  label_order = ["namespace", "stage", "name"]
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.21.0"

  name            = module.label.id
  cidr            = "10.42.0.0/16"
  azs             = ["${var.region}a", "${var.region}b"]
  private_subnets = ["10.42.1.0/24", "10.42.2.0/24"]
  public_subnets  = ["10.42.101.0/24", "10.42.102.0/24"]

  enable_nat_gateway = false
  tags               = module.label.tags
}

module "web_sg" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-security-group.git//modules/http-80?ref=v5.3.0"

  name                = "${module.label.id}-web"
  vpc_id              = module.vpc.vpc_id
  ingress_cidr_blocks = ["0.0.0.0/0"]
}

module "assets_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "4.6.0"

  bucket_prefix = "${module.label.id}-assets-"
  versioning = {
    enabled = true
  }
  tags = module.label.tags
}

module "logs_bucket" {
  source  = "cloudposse/s3-bucket/aws"
  version = "4.10.0"

  namespace          = "acme"
  stage              = "demo"
  name               = "logs"
  user_enabled       = true
  versioning_enabled = false
}

module "app_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-assumable-role"
  version = "5.52.2"

  create_role             = true
  role_name               = "${module.label.id}-app"
  trusted_role_services   = ["ec2.amazonaws.com"]
  role_requires_mfa       = false
  custom_role_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}

module "service" {
  source = "./modules/service"

  name   = var.name
  vpc_id = module.vpc.vpc_id
}

resource "null_resource" "release_marker" {
  triggers = {
    vpc = module.vpc.vpc_id
  }
}
