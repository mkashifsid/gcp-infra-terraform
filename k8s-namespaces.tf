# The infra repo owns cluster-level / persistent objects only: namespaces,
# the DB credentials secret, and the reserved public IP for the Ingress.
# Deployments, Services, and the Ingress resource itself are owned by the
# app repo's CD pipeline (kubectl/kustomize) — keeping app releases decoupled
# from infrastructure changes.

locals {
  environments = {
    production = var.app_namespace          # e.g. "demo-app"
    staging    = "${var.app_namespace}-staging"
  }
}

resource "kubernetes_namespace" "app" {
  for_each = local.environments

  metadata {
    name = each.value
    labels = {
      environment = each.key
    }
  }

  depends_on = [google_container_node_pool.primary_nodes]
}

resource "kubernetes_secret" "db_creds" {
  for_each = local.environments

  metadata {
    name      = "db-credentials"
    namespace = kubernetes_namespace.app[each.key].metadata[0].name
  }

  data = {
    DB_HOST     = google_sql_database_instance.postgres.private_ip_address
    DB_NAME     = var.db_name
    DB_USER     = var.db_user
    DB_PASSWORD = random_password.db_password.result
  }
}

# Reserved public IP for the production Ingress (created here so it's
# stable across app deploys; referenced by name in the app repo's
# k8s/overlays/production/ingress.yaml annotation).
resource "google_compute_global_address" "app_ip" {
  name = "${var.cluster_name}-app-ip"
}
