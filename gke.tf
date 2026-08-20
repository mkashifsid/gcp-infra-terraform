resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.region # Autopilot clusters are regional only — zonal isn't supported

  enable_autopilot = true

  network    = google_compute_network.vpc.id
  subnetwork = google_compute_subnetwork.subnet.id

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  release_channel {
    channel = "REGULAR" # Autopilot requires an explicit release channel, unlike Standard
  }

  deletion_protection = false
}

# --- No google_container_node_pool resource at all ---
# Autopilot provisions/scales/upgrades nodes automatically based on pod
# resource requests. There's nothing here to manage.

data "google_client_config" "default" {}

data "google_container_cluster" "primary" {
  name       = google_container_cluster.primary.name
  location   = var.region
  depends_on = [google_container_cluster.primary]
}
