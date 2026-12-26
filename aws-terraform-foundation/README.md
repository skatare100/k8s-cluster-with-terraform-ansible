# AWS Terraform Network Foundation

A reusable Terraform module that provisions a tagged AWS VPC with public and private subnets, an Internet Gateway, and separate route tables. It is designed as a portfolio lab: validate locally and review a plan before applying anything.

## Architecture

- One VPC with DNS support and hostnames enabled.
- Public subnets mapped to the supplied Availability Zones, with an Internet Gateway and default route. Automatic public IPv4 assignment is disabled; assign public addresses explicitly to workloads that require them.
- Private subnets with a separate route table.
- Optional single NAT Gateway for private-subnet outbound access. NAT is **disabled by default** because it has ongoing hourly and data-processing charges.
- Outputs for VPC, subnet, and optional NAT Gateway IDs.

## Requirements

- Terraform >= 1.6
- AWS provider 5.x
- AWS credentials only when you intentionally run a plan/apply against your own account.

## Validate without AWS credentials

From this directory:

```sh
terraform fmt -check -recursive
cd examples/dev
terraform init -backend=false
terraform validate
```

These commands initialize provider plugins and validate configuration; they do not create AWS resources. The GitHub Actions workflow runs the same non-deploying checks.

## Use the module

See [examples/dev](examples/dev). Set `aws_region` and availability zones that exist in your chosen region. The example keeps NAT disabled.

To enable NAT, set `enable_nat_gateway = true` in the module call and review the resulting cost implications first. This creates one NAT Gateway in the first public subnet and routes private-subnet default traffic through it; it is a cost-conscious lab topology, not a highly available production NAT design.

## Safety and production considerations

- No AWS access keys, account IDs, state files, or credentials belong in this repository.
- Configure a remote encrypted Terraform backend with locking before team use; do not commit local state.
- Review CIDR overlap and region/AZ availability before applying.
- Restrict outbound access and add application-specific security groups at the workload layer.
- A single NAT Gateway is a single-AZ dependency. Production deployments should assess per-AZ NAT, egress controls, flow logs, and cost.
- Nothing in CI applies infrastructure or accesses an AWS account.

## Scope

This module intentionally creates network primitives only. It does not create compute, databases, Kubernetes clusters, or IAM users/roles.
