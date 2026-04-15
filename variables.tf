variable "aws_region" {
  default = "us-east-1"
}

variable "vpc_name" {
  default = "CorpProd"
}
variable "ipv4_cidr" {
  default = "10.0.0.0/16"
}
variable "vpc_tenancy" {
  default = "default"
}

variable "vpc_subnet_config_pub" {
  type = map(any)
  default = {
    "Public_Subnet_A" = { az = "ap-south-1a", subnet = "10.0.0.0/24", type = "Public" }
    "Public_Subnet_B" = { az = "ap-south-1b", subnet = "10.0.1.0/24", type = "Public" }
  }
}
variable "vpc_subnet_config_pri" {
  type = map(any)
  default = {
    "Private_Subnet_A" = { az = "ap-south-1a", subnet = "10.0.64.0/20", type = "Private" }
    "Private_Subnet_B" = { az = "ap-south-1b", subnet = "10.0.96.0/20", type = "Private" }
  }
}



variable "int_gwy_name" {
  default = "IntGwy_CorpProd"
}