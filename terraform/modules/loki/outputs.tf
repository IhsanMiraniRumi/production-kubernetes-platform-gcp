
output "instance_name" {
  value = google_compute_instance.loki.name
}

output "internal_ip" {
  description = "Internal IP of the Loki VM — this is what Alloy/Promtail push logs to."
  value       = google_compute_instance.loki.network_interface[0].network_ip
}

output "self_link" {
  value = google_compute_instance.loki.self_link
}

output "data_disk_name" {
  value = google_compute_disk.loki_data.name
}
