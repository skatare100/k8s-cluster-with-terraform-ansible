variable "kubeconfig_path" {
  description = "Optional kubeconfig path; null uses provider default discovery."
  type        = string
  default     = null
  nullable    = true
}

variable "namespace" {
  description = "Namespace in which the application is deployed."
  type        = string
  default     = "nginx-demo"
}

variable "replicas" {
  description = "Number of NGINX pod replicas."
  type        = number
  default     = 2
  validation {
    condition     = var.replicas >= 1 && var.replicas <= 20 && floor(var.replicas) == var.replicas
    error_message = "replicas must be a whole number between 1 and 20."
  }
}

variable "image" {
  description = "Container image for the NGINX deployment."
  type        = string
  default     = "nginx:1.27.5-alpine"
}
