provider "aws" {
  region = var.aws_region
}

module "network" {
  source = "../.."

  name                 = "portfolio-dev"
  vpc_cidr             = "10.40.0.0/16"
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = ["10.40.1.0/24", "10.40.2.0/24"]
  private_subnet_cidrs = ["10.40.11.0/24", "10.40.12.0/24"]
  enable_nat_gateway   = false

  tags = {
    Environment = "dev"
    Project     = "aws-network-foundation"
    ManagedBy   = "Terraform"
  }
}
