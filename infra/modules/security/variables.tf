variable "env_name" {
  type = string
  description = "Environment name (dev, staging, prod), used in resource naming"
}

variable "vpc_id" {
    type = string
    description = "VPC ID these security groups belong to"
}

