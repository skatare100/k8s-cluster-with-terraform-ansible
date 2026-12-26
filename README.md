# Kubernetes application deployment with Terraform and Ansible

This repository contains three related DevOps labs. Start with the headline projects:

- **[`platform-lab/`](platform-lab/)** — a production-style Kubernetes platform lab: a FastAPI service delivered as a non-root container, deployed with Kubernetes manifests and Argo CD GitOps, with health/readiness probes, Prometheus metrics, a k6 load test, and CI tests plus Trivy/Gitleaks scanning. Note: the Deployment references `ghcr.io/skatare100/platform-lab-api:latest`; that image still needs to be built and published (ideally with an immutable tag) before the manifests can pull it.
- **[`aws-terraform-foundation/`](aws-terraform-foundation/)** — a reusable Terraform module for a tagged AWS VPC with public/private subnets, an Internet Gateway, separate route tables, and an optional (off by default, for cost) single NAT Gateway.

The root project demonstrates two alternative ways to deploy a small NGINX application to an existing Kubernetes cluster. It does not create an EKS cluster or worker nodes.

## Included (root NGINX deployment)
- Terraform configuration for a Deployment and ClusterIP Service.
- An Ansible playbook that applies equivalent Kubernetes resources.
- Example variables and GitHub Actions validation.

Use one deployment tool per environment. Do not manage the same Kubernetes objects with Terraform and Ansible at the same time.

## Prerequisites
- An existing Kubernetes cluster and working kubectl context.
- Terraform 1.5 or later for the Terraform path.
- Python, Ansible, and the kubernetes.core collection for the Ansible path.
- Kubernetes API credentials available through kubeconfig.

## Terraform deployment
From the terraform directory, copy terraform.tfvars.example to terraform.tfvars, then run terraform init, terraform fmt -check, terraform validate, terraform plan, and terraform apply. The provider uses kubeconfig_path when set; otherwise it uses normal kubeconfig discovery.

Run terraform destroy from the same directory to remove the resources managed by Terraform.

## Ansible deployment (alternative)
From the repository root, install the collection with ansible-galaxy collection install -r ansible/requirements.yml, then run ansible-playbook -i localhost, ansible/deploy-k8s.yml.

The playbook uses the current Kubernetes context and manages the same object names as Terraform. Do not run both approaches against the same namespace.

## Security and state
Terraform state can contain infrastructure metadata and sensitive values. State files, plans, and local provider working directories are excluded from Git. Keep shared state in a protected remote backend and provide backend credentials outside source control. The repository does not prescribe a backend because the target cluster and storage account are environment-specific.

Removing a state file from the latest commit does not remove earlier Git history. Review history and rotate credentials that may have been exposed.

## Validation
GitHub Actions checks Terraform formatting and validation and checks Ansible syntax. These checks do not connect to a live cluster or prove that a deployment will succeed in your environment.
