resource "google_compute_address" "loki_ip" {
  count  = var.enable_external_ip ? 1 : 0
  name   = "${var.name}-ip"
  region = var.region
}

resource "google_compute_firewall" "loki_ssh" {
  name    = "${var.name}-allow-ssh"
  network = var.network

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs
  target_tags   = var.tags
}

# Loki push/query API — restricted to in-VPC callers (GKE nodes + pod IP
# range), since Alloy/Promtail pods push logs here over the internal network.
resource "google_compute_firewall" "allow_loki_api" {
  name    = "${var.name}-allow-api"
  network = var.network

  allow {
    protocol = "tcp"
    ports    = ["3100"]
  }

  source_ranges = var.allowed_loki_push_cidrs
  target_tags   = var.tags
}

# Node Exporter metrics — allow Prometheus to scrape Loki VM
resource "google_compute_firewall" "allow_node_exporter" {
  name    = "${var.name}-allow-node-exporter"
  network = var.network

  allow {
    protocol = "tcp"
    ports    = ["9100"]
  }

  # Prometheus/GKE source ranges only
  source_ranges = var.allowed_node_exporter_scrape_cidrs

  target_tags = var.tags
}

# Separate persistent disk for Loki data so it survives instance
# recreation/resizing independently of the boot disk.
resource "google_compute_disk" "loki_data" {
  name    = "${var.name}-data"
  type    = var.data_disk_type
  zone    = var.zone
  size    = var.data_disk_size

  lifecycle {
    prevent_destroy = true # must keep true
  }
}

resource "google_compute_instance" "loki" {
  name         = var.name
  machine_type = var.machine_type
  zone         = var.zone
  tags         = var.tags

  boot_disk {
    auto_delete = true

    initialize_params {
      image = var.image
      size  = var.boot_disk_size
      type  = var.boot_disk_type
    }
  }

  attached_disk {
    source      = google_compute_disk.loki_data.self_link
    device_name = "loki-data"
  }

  network_interface {
    subnetwork = var.subnet_self_link

    dynamic "access_config" {
      for_each = var.enable_external_ip ? [1] : []
      content {
        nat_ip = google_compute_address.loki_ip[0].address
      }
    }
  }

  service_account {
    email  = var.service_account_email
    scopes = ["cloud-platform"]
  }

  metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
    enable-oslogin="FALSE"
  }

  allow_stopping_for_update = true
}
