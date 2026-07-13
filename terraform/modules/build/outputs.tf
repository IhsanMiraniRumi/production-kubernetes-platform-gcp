output "public_ip" {
  value = var.enable_external_ip ? google_compute_address.build_ip[0].address : null
}

output "private_ip" {
  value = google_compute_instance.build.network_interface[0].network_ip
}

output "instance_name" {
  value = google_compute_instance.build.name
}