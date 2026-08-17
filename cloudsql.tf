resource "random_password" "db_password" {
  length  = 20
  special = false
}

resource "google_sql_database_instance" "postgres" {
  name             = "${var.cluster_name}-pg"
  database_version = "POSTGRES_15"
  region           = var.region

  deletion_protection = false

  settings {
    tier              = var.db_tier
    availability_type = "ZONAL" # cheapest; use REGIONAL for HA (2x cost)
    disk_size         = 10
    disk_type         = "PD_HDD"
    disk_autoresize   = false

    backup_configuration {
      enabled = false # keep it off to save cost in a sandbox; turn on for anything real
    }

    ip_configuration {
      ipv4_enabled    = false # private IP only, no public endpoint
      private_network = google_compute_network.vpc.id
    }
  }

  depends_on = [google_service_networking_connection.private_vpc_connection]
}

resource "google_sql_database" "app_db" {
  name     = var.db_name
  instance = google_sql_database_instance.postgres.name
}

resource "google_sql_user" "app_user" {
  name     = var.db_user
  instance = google_sql_database_instance.postgres.name
  password = random_password.db_password.result
}
