resource "google_compute_global_address" "private_ip" {
  name          = "${var.instance_name}-private-ip"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = var.network_self_link
}

resource "google_service_networking_connection" "private_vpc" {
  network = var.network_self_link
  service = "servicenetworking.googleapis.com"

  reserved_peering_ranges = [
    google_compute_global_address.private_ip.name
  ]
}

resource "google_sql_database_instance" "postgres" {
  name             = var.instance_name
  region           = var.region
  database_version = "POSTGRES_17"

  deletion_protection = false

  settings {
    edition = "ENTERPRISE"

    tier = "db-custom-1-3840"

    availability_type = "ZONAL"

    disk_type = "PD_SSD"
    disk_size = 10

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.network_self_link
    }

    backup_configuration {
      enabled = false
    }
  }

  depends_on = [
    google_service_networking_connection.private_vpc
  ]
}

resource "google_sql_database" "db" {

  name     = var.database_name
  instance = google_sql_database_instance.postgres.name
}

resource "google_sql_user" "logic" {
  instance = google_sql_database_instance.postgres.name
  name     = var.database_user
  password = var.database_password
}