resource "google_artifact_registry_repository" "repo" {
  location      = var.region
  repository_id = "${var.cluster_name}-repo"
  format        = "DOCKER"
  description   = "Sample app images for the GKE demo"
}
