variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "Region for the Loki VM"
  type        = string
}

variable "zone" {
  description = "Zone for the Loki VM"
  type        = string
}

variable "name" {
  description = "Base name for the Loki instance and related resources"
  type        = string
}

variable "machine_type" {
  description = "Machine type for the Loki VM (kept small since it's single-tenant/dev)"
  type        = string
}

variable "boot_disk_size" {
  description = "Boot disk size in GB"
  type        = number
}

variable "boot_disk_type" {
  description = "Boot disk type"
  type        = string
}

variable "data_disk_size" {
  description = "Size in GB of the separate persistent disk used for Loki chunks/index storage"
  type        = number
}

variable "data_disk_type" {
  description = "Disk type for the Loki data disk"
  type        = string
}

variable "network" {
  description = "VPC network name"
  type        = string
}

variable "subnetwork" {
  description = "Subnetwork name"
  type        = string
}

variable "subnet_self_link" {
  description = "Self link of the subnetwork"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for the default user"
  type        = string
}

variable "service_account_email" {
  description = "Service account email to attach to the Loki VM"
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "CIDR ranges allowed to SSH into the Loki VM"
  type        = list(string)
}

variable "allowed_loki_push_cidrs" {
  description = "CIDR ranges allowed to reach the Loki push/query API (3100). Should cover GKE node subnet and pod IP range, since Alloy pods will connect from pod IPs."
  type        = list(string)
}

variable "labels" {
  description = "Labels applied to the instance"
  type        = map(string)
  default = {}
}

