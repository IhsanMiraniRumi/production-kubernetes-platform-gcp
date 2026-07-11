resource "google_compute_address" "build_ip" {
  count  = var.enable_external_ip ? 1 : 0
  name   = "${var.name}-ip"
  region = var.region
}

resource "google_compute_firewall" "build_ssh" {
  name    = "${var.name}-allow-ssh"
  network = var.network

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs

  target_tags = var.tags
}

resource "google_compute_instance" "build" {
  name         = var.name
  zone         = var.zone
  machine_type = var.machine_type

  tags = var.tags

  boot_disk {
    auto_delete = true

    initialize_params {
      image = var.image
      size  = var.disk_size
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = var.subnet_self_link

    dynamic "access_config" {
      for_each = var.enable_external_ip ? [1] : []
      content {
        nat_ip = google_compute_address.build_ip[0].address
      }
    }
  }

  metadata = {
    ssh-keys       = "ubuntu:${var.ssh_public_key}"
    enable-oslogin = "FALSE"
  }

  service_account {
    email = var.service_account_email

    scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }
}