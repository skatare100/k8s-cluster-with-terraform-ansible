variable "name" {
  description = "Prefix used to name network resources."
  type        = string
  default     = "platform"
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.name))
    error_message = "name may contain only letters, numbers, and hyphens."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR range for the VPC."
  type        = string
  default     = "10.40.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones used by subnet lists, in matching order."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
  validation {
    condition     = length(var.availability_zones) >= 1
    error_message = "At least one availability zone is required."
  }
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs; each item maps to the same-index availability zone."
  type        = list(string)
  default     = ["10.40.1.0/24", "10.40.2.0/24"]
  validation {
    condition     = length(var.public_subnet_cidrs) <= length(var.availability_zones)
    error_message = "There cannot be more public subnets than availability zones."
  }
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs; each item maps to the same-index availability zone."
  type        = list(string)
  default     = ["10.40.11.0/24", "10.40.12.0/24"]
  validation {
    condition     = length(var.private_subnet_cidrs) <= length(var.availability_zones)
    error_message = "There cannot be more private subnets than availability zones."
  }
}

variable "enable_nat_gateway" {
  description = "Create one NAT Gateway for private subnet egress. This incurs hourly and data-processing charges."
  type        = bool
  default     = false
  validation {
    condition     = !var.enable_nat_gateway || length(var.public_subnet_cidrs) > 0
    error_message = "A public subnet is required when enable_nat_gateway is true."
  }
}

variable "tags" {
  description = "Tags applied to all supported resources."
  type        = map(string)
  default     = {}
}
