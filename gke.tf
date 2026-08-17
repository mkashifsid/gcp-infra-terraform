resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.zone # zonal cluster: cheaper than regional, and GCP gives 1 zonal cluster/billing account free

  network    = google_compute_network.vpc.id
  subnetwork = google_compute_subnetwork.subnet.id

  # Manage node pools separately (best practice) instead of the default pool
  remove_default_node_pool = true
  initial_node_count       = 1

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  # Nodes have no public IP; egress goes through Cloud NAT
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false # keep the control-plane endpoint public so `kubectl`/Terraform can reach it from your laptop
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  deletion_protection = false # this is a learning sandbox — allow `terraform destroy` to actually delete it
}

resource "google_container_node_pool" "primary_nodes" {
  name     = "${var.cluster_name}-pool"
  location = var.zone
  cluster  = google_container_cluster.primary.name

  autoscaling {
    min_node_count = var.node_min_count
    max_node_count = var.node_max_count
  }

  node_config {
    machine_type = var.node_machine_type
    disk_size_gb = 30
    disk_type    = "pd-standard"
    spot         = var.use_spot_nodes

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}

# --- Data sources used to configure the kubernetes provider (see versions.tf) ---

data "google_client_config" "default" {}

data "google_container_cluster" "primary" {
  name       = google_container_cluster.primary.name
  location   = var.zone
  depends_on = [google_container_cluster.primary]
}
