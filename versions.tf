terraform {
  required_version = ">= 1.5.0"

  # Remote state is required here — GitHub Actions runs start with no local
  # state, so without this every CI run would think nothing exists yet.
  # Create the bucket once, by hand, before the first `terraform init`:
  #   gsutil mb -l us-central1 gs://YOUR_PROJECT_ID-tfstate
  #   gsutil versioning set on gs://YOUR_PROJECT_ID-tfstate
  # triggerrr
  backend "gcs" {
    bucket = "dev-voice-467508-j1-tfstate"
    prefix = "gke-cloudsql-demo"
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.40"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.40"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.31"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.14"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}

# Configured after the GKE cluster is created — see gke.tf for the
# data sources that feed host/token/ca_certificate below.
provider "kubernetes" {
  host                   = "https://${data.google_container_cluster.primary.endpoint}"
  token                  = data.google_client_config.default.access_token
  cluster_ca_certificate = base64decode(data.google_container_cluster.primary.master_auth[0].cluster_ca_certificate)
}

provider "helm" {
  kubernetes {
    host                   = "https://${data.google_container_cluster.primary.endpoint}"
    token                  = data.google_client_config.default.access_token
    cluster_ca_certificate = base64decode(data.google_container_cluster.primary.master_auth[0].cluster_ca_certificate)
  }
}

