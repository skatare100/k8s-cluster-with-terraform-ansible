output "deployment_name" {
  description = "Name of the Kubernetes Deployment."
  value       = kubernetes_deployment.nginx.metadata[0].name
}
output "service_name" {
  description = "Name of the Kubernetes Service."
  value       = kubernetes_service.nginx.metadata[0].name
}
output "service_namespace" {
  description = "Namespace containing the Service."
  value       = kubernetes_service.nginx.metadata[0].namespace
}
output "service_cluster_ip" {
  description = "Cluster-internal IP assigned to the Service."
  value       = kubernetes_service.nginx.spec[0].cluster_ip
}
