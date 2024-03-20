terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket         = "terraform-state-staging-governed"
    key            = "staging/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks-staging"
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
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "staging"
      ManagedBy   = "terraform"
      Repository  = "terraform-governed-monorepo"
      CostCenter  = var.cost_center
      Owner       = var.owner
    }
  }
}

module "vpc" {
  source = "../../modules/vpc"

  environment        = "staging"
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  private_subnets    = var.private_subnets
  public_subnets     = var.public_subnets
}

module "eks" {
  source = "../../modules/eks"

  environment        = "staging"
  cluster_name       = "${var.project_name}-staging"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  node_instance_type = var.eks_node_instance_type
  node_desired_count = var.eks_node_desired_count
  node_min_count     = var.eks_node_min_count
  node_max_count     = var.eks_node_max_count
}

module "rds" {
  source = "../../modules/rds"

  environment        = "staging"
  identifier         = "${var.project_name}-staging"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  instance_class     = var.rds_instance_class
  allocated_storage  = var.rds_allocated_storage
  engine_version     = var.rds_engine_version
  database_name      = var.database_name
  master_username    = var.database_username
  multi_az           = true
  deletion_protection = false
}
