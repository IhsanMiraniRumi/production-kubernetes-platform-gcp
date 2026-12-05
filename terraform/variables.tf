variable "project_id" {
  type        = string
  description = "GCP Project ID"
}

variable "region" {
  type = string
}

variable "zone" {
  type = string
}

variable "environment" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "cluster_name" {
  type        = string
  description = "Name of the GKE cluster"
}

###

variable "zones" {
  description = "Zones where worker nodes will be created"
  type        = list(string)
}

variable "network" {
  description = "VPC network name"
  type        = string
}

variable "subnetwork" {
  description = "Subnetwork name"
  type        = string
}

variable "subnet_cidr" {
  description = "Primary subnet CIDR for GKE nodes"
  type        = string
}

variable "pods_range_name" {
  description = "Secondary subnet range name for Pods"
  type        = string
}

variable "pods_range_cidr" {
  description = "Secondary subnet CIDR for Pods"
  type        = string
}

variable "services_range_name" {
  description = "Secondary subnet range name for Services"
  type        = string
}

variable "services_range_cidr" {
  description = "Secondary subnet CIDR for Services"
  type        = string
}

variable "node_pools" {
  description = "Node pool definitions"

  type = list(object({
    name               = string
    machine_type       = string
    node_locations     = string
    min_count          = number
    max_count          = number
    disk_size_gb       = number
    disk_type          = string
    image_type         = string
    auto_repair        = bool
    auto_upgrade       = bool
    preemptible        = bool
    initial_node_count = number
    spot               = optional(bool, false)
    location_policy    = optional(string, "BALANCED")
  }))
}

variable "cluster_autoscaling" {
  type = object({
    enabled    = bool
    cpu_min    = number
    cpu_max    = number
    memory_min = number
    memory_max = number
  })
}

variable "enable_private_nodes" {
  type = bool
}

variable "master_authorized_networks" {
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
}

variable "release_channel" {
  type = string
}

variable "artifact_registry_services" {
  type = map(object({
    description = string
  }))
  description = "Map of services to create independent Artifact Registry repositories for."
}

variable "labels" {
  type        = map(string)
  description = "A map of labels to assign to the resources."
  default     = {}
}

variable "postgres_password" {
  sensitive = true
}

variable "router_name" {
  type = string
}

variable "nat_name" {
  type = string
}