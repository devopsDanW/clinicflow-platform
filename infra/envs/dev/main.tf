module "network" {
  source              = "../../modules/network"
  env_name            = "dev"
  vpc_cidr            = var.vpc_cidr
  availability_zones  = var.availability_zones
  public_subnet_cidrs = var.public_subnet_cidrs
  web_subnet_cidrs    = var.web_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  data_subnet_cidrs   = var.data_subnet_cidrs
  nat_gateway_count   = var.nat_gateway_count

  enable_interface_endpoints = var.enable_interface_endpoints
  web_sg_id                  = module.security.web_sg_id
  api_sg_id                  = module.security.api_sg_id
}

module "security" {
  source   = "../../modules/security"
  env_name = "dev"
  vpc_id   = module.network.vpc_id
}