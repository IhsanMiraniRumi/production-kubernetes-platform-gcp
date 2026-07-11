output "public_ip" {
  value = google_compute_address.openvpn_ip.address
}

output "private_ip" {
  value = google_compute_instance.openvpn.network_interface[0].network_ip
}

output "instance_name" {
  value = google_compute_instance.openvpn.name
}