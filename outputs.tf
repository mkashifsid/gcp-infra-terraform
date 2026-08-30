output "gke_cluster_name" {
  value = google_container_cluster.primary.name
}

output "gke_get_credentials_command" {
  value = "gcloud container clusters get-credentials ${google_container_cluster.primary.name} --region ${var.region} --project ${var.project_id}"
}

output "cloudsql_instance_connection_name" {
  value = google_sql_database_instance.postgres.connection_name
}

output "cloudsql_private_ip" {
  value = google_sql_database_instance.postgres.private_ip_address
}

output "artifact_registry_repo" {
  value = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.repo.repository_id}"
}

output "load_balancer_static_ip" {
  description = "Reserved public IP for the Ingress. DNS/propagation on the LB itself can take 5-10 min after apply."
  value       = google_compute_global_address.app_ip.address
}

output "db_password" {
  value     = random_password.db_password.result
  sensitive = true
}

output "workload_identity_provider" {
  description = "Full resource name to use as `workload_identity_provider` in google-github-actions/auth"
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "infra_ci_service_account_email" {
  value = google_service_account.infra_ci.email
}

output "app_ci_service_account_email" {
  value = google_service_account.app_ci.email
}

output "argocd_admin_password_command" {
  description = "Run this after apply to fetch Argo CD's auto-generated admin password"
  value       = "kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
}

output "argocd_port_forward_command" {
  description = "Run this to access the Argo CD UI at https://localhost:8080"
  value       = "kubectl -n argocd port-forward svc/argocd-server 8080:443"
}

