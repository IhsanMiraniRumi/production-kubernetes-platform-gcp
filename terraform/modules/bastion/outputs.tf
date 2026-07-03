output "public_ip" {
  value = google_compute_address.bastion_ip.address
}

output "private_ip" {
  value = google_compute_instance.bastion.network_interface[0].network_ip
}

output "instance_name" {
  value = google_compute_instance.bastion.name
}