variable "env_name" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "availability_zones" {
  type        = list(string)
  description = "The two availability zones to spread subnets across"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for two public subnets"
}

variable "web_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for web tier subnets"
}

variable "app_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for app tier subnets"
}

variable "data_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for data tier subnets"
}

variable "nat_gateway_count" {
  type        = number
  description = "Number of NAT gateway, 1 for Dev and staging, 2 for Prod"

  validation {
    condition     = contains([1, 2], var.nat_gateway_count)
    error_message = "nat gateway count must be 1 or 2"
  }
}

variable "enable_interface_endpoints" {
  type = bool
  description = "Whether to create interface VPC endpoints (true in prod, false in dev/staging)"
}

variable "web_sg_id" {
  type = string
  description = "security group for web tier, allow to reach interface endpoints"
  default = null

  validation {
    condition = !var.enable_interface_endpoints || var.web_sg_id != null
    error_message = "web_sg_id is required when enable_interface_endpoints is true"
  }
}

variable "api_sg_id" {
  type = string
  description = "security group for app tier, allow to reach interface endpoints"
  default = null

  validation {
    condition = !var.enable_interface_endpoints || var.api_sg_id != null
    error_message = "api_sg_id is required when enable_interface_endpoints is true"
  }
}