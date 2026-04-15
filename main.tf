terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">=6.30"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "./modules/vpc"

  vpc_name              = var.vpc_name
  ipv4_cidr             = var.ipv4_cidr
  vpc_tenancy           = var.vpc_tenancy
  vpc_subnet_config_pub = var.vpc_subnet_config_pub
  vpc_subnet_config_pri = var.vpc_subnet_config_pri
  int_gwy_name          = var.int_gwy_name

}