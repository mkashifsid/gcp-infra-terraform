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
  default     = "gcp-app"
}
