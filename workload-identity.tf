# Lets GitHub Actions authenticate to GCP via short-lived OIDC tokens —
# no service-account JSON keys stored as GitHub secrets.

resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "github-actions-pool"
  display_name              = "GitHub Actions"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-actions-provider"
  display_name                       = "GitHub Actions OIDC"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
    "attribute.ref"        = "assertion.ref"
  }

  # Restrict to your GitHub org so no other GitHub account can mint tokens for this pool
  attribute_condition = "assertion.repository_owner == '${var.github_org}'"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

# --- Service account used by the INFRA repo's Terraform CI/CD ---
# Broad-ish for a learning sandbox (plan/apply covers network, GKE, SQL, IAM).
# Worth tightening to custom roles once you're comfortable with what
# `terraform plan` actually touches — good exercise in itself.

resource "google_service_account" "infra_ci" {
  account_id   = "infra-ci"
  display_name = "GitHub Actions - gcp-infra-terraform repo"
}

resource "google_project_iam_member" "infra_ci_editor" {
  project = var.project_id
  role    = "roles/editor"
  member  = "serviceAccount:${google_service_account.infra_ci.email}"
}

resource "google_project_iam_member" "infra_ci_security_admin" {
  project = var.project_id
  role    = "roles/iam.securityAdmin" # needed because Terraform here also manages IAM bindings / WIF
  member  = "serviceAccount:${google_service_account.infra_ci.email}"
}

resource "google_service_account_iam_member" "infra_ci_wif_binding" {
  service_account_id = google_service_account.infra_ci.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${var.github_org}/${var.infra_repo_name}"
}

# --- Service account used by the APP repo's CI/CD (build/push image, deploy to GKE) ---
# Deliberately narrow: it can push images and act on the cluster, nothing else.

resource "google_service_account" "app_ci" {
  account_id   = "app-ci"
  display_name = "GitHub Actions - gcp-app repo"
}

resource "google_project_iam_member" "app_ci_artifact_writer" {
  project = var.project_id
  role    = "roles/artifactregistry.writer"
  member  = "serviceAccount:${google_service_account.app_ci.email}"
}

resource "google_project_iam_member" "app_ci_gke_developer" {
  project = var.project_id
  role    = "roles/container.developer" # kubectl apply/get/rollout within namespaces, not cluster admin
  member  = "serviceAccount:${google_service_account.app_ci.email}"
}

resource "google_service_account_iam_member" "app_ci_wif_binding" {
  service_account_id = google_service_account.app_ci.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${var.github_org}/${var.app_repo_name}"
}
