resource "google_compute_address" "openvpn_ip" {
  name   = "${var.name}-ip"
  region = var.region
}

resource "google_compute_firewall" "allow_vpn" {
  name    = "${var.name}-allow-vpn"
  network = var.network

  allow {
    protocol = "udp"
    ports    = ["1194"]
  }

  source_ranges = var.allowed_vpn_cidrs
  target_tags   = var.tags
}

resource "google_compute_firewall" "allow_ssh" {
  name    = "${var.name}-allow-ssh"
  network = var.network

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs
  target_tags   = var.tags
}

resource "google_compute_instance" "openvpn" {
  name         = var.name
  machine_type = var.machine_type
  zone         = var.zone
  tags         = var.tags

  boot_disk {
    auto_delete = true

    initialize_params {
      image = var.image
      size  = var.disk_size
      type  = var.disk_type
    }
  }

  network_interface {
    subnetwork = var.subnet_self_link

    access_config {
      nat_ip = google_compute_address.openvpn_ip.address
    }
  }

  service_account {
    email  = var.service_account_email
    scopes = ["cloud-platform"]
  }

  metadata = {
    ssh-keys       = "ubuntu:${var.ssh_public_key}"
    enable-oslogin = "FALSE"
  }
}