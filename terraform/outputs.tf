output "cluster_name" {
  value = module.gke.cluster_name
}

output "cluster_endpoint" {
  value     = module.gke.cluster_endpoint
  sensitive = true
}

output "cluster_location" {
  value = module.gke.cluster_location
}

output "node_pool_names" {
  value = module.gke.node_pool_names
}

output "bastion_private_ip" {
  value = module.bastion.private_ip
}

output "loki_private_ip" {
  value = module.loki.private_ip
}

output "build_public_ip" {
  value = module.build.private_ip
}

output "openvpn_public_ip" {
  value = module.openvpn.public_ip
}

output "registry_urls" {
  description = "Map of microservice names to their full Google Artifact Registry Docker repository URLs"
  value = {
    for service, repo in module.artifact_registry_services : service => repo.registry_url
  }
}