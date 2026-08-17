variable "project_id" {
  description = "GCP project ID (your free-tier trial project)"
  type        = string
}

variable "region" {
  description = "Region for regional resources"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Zone for the (zonal) GKE cluster"
  type        = string
  default     = "us-central1-a"
}

variable "cluster_name" {
  description = "GKE cluster name"
  type        = string
  default     = "demo-gke"
}

variable "node_machine_type" {
  description = "Machine type for GKE nodes. e2-small keeps this cheap."
  type        = string
  default     = "e2-small"
}

variable "node_min_count" {
  description = "Minimum nodes in the autoscaling node pool"
  type        = number
  default     = 2
}

variable "node_max_count" {
  description = "Maximum nodes in the autoscaling node pool"
  type        = number
  default     = 3
}

variable "use_spot_nodes" {
  description = "Use Spot VMs for nodes to cut cost further (fine for a learning sandbox, not for anything you need to stay up)"
  type        = bool
  default     = true
}

variable "db_tier" {
  description = "Cloud SQL machine tier"
  type        = string
  default     = "db-f1-micro"
}

variable "db_name" {
  description = "Application database name"
  type        = string
  default     = "appdb"
}

variable "db_user" {
  description = "Application database user"
  type        = string
  default     = "appuser"
}

variable "app_namespace" {
  description = "Kubernetes namespace for the sample app"
  type        = string
  default     = "demo-app"
}

variable "github_org" {
  description = "Your GitHub username or org (used to scope Workload Identity Federation)"
  type        = string
}

variable "infra_repo_name" {
  description = "Name of the infra Terraform repo on GitHub"
  type        = string
  default     = "gcp-infra-terraform"
}

variable "app_repo_name" {
  description = "Name of the application code repo on GitHub"
  type        = string
  default     = "app-code"
}
