# Separate persistent disk for Loki data so it survives instance
# recreation/resizing independently of the boot disk.
resource "google_compute_disk" "loki_data" {
  project = var.project_id
  name    = "${var.name}-data"
  type    = var.data_disk_type
  zone    = var.zone
  size    = var.data_disk_size
  labels  = var.labels
}

resource "google_compute_instance" "loki" {
  project      = var.project_id
  name         = var.name
  machine_type = var.machine_type
  zone         = var.zone
  tags         = var.tags
  labels       = var.labels

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = var.boot_disk_size
      type  = var.boot_disk_type
    }
  }

  attached_disk {
    source      = google_compute_disk.loki_data.self_link
    device_name = "loki-data"
  }

  network_interface {
    network    = var.network
    subnetwork = var.subnetwork
    # No external IP: matches the internal-only pattern of the bastion/build
    # VMs. Reachable within the VPC (from GKE nodes/pods) and via the
    # bastion for SSH if needed.
  }

  service_account {
    email  = var.service_account_email
    scopes = ["cloud-platform"]
  }

  metadata = {
    ssh-keys = "loki-admin:${var.ssh_public_key}"
  }

  metadata_startup_script = templatefile("${path.module}/templates/startup.sh.tpl", {
    loki_config  = templatefile("${path.module}/templates/loki-config.yaml.tpl", {})
    loki_version = var.loki_version
  })

  allow_stopping_for_update = true
}

# Loki push/query API — restricted to in-VPC callers (GKE nodes + pod IP
# range), since Alloy/Promtail pods push logs here over the internal network.
resource "google_compute_firewall" "allow_loki_api" {
  project = var.project_id
  name    = "${var.name}-allow-api"
  network = var.network

  allow {
    protocol = "tcp"
    ports    = ["3100"]
  }

  source_ranges = var.allowed_loki_push_cidrs
  target_tags   = var.tags
}

resource "google_compute_firewall" "allow_loki_ssh" {
  project = var.project_id
  name    = "${var.name}-allow-ssh"
  network = var.network

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs
  target_tags   = var.tags
}

