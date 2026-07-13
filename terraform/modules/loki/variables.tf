variable "region" {
  type        = string
}

variable "zone" {
  type        = string
}

variable "name" {
  type        = string
}

variable "machine_type" {
  type        = string
  default = "e2-medium"
}

variable "image" {
  default = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2404-lts-amd64"
}

variable "boot_disk_size" {
  type        = number
  default = 15
}

variable "boot_disk_type" {
  default = "pd-balanced"
}

variable "data_disk_size" {
  type        = number
  default = 20
}

variable "data_disk_type" {
  default = "pd-balanced"
}

variable "network" {
  type        = string
}

variable "subnetwork" {
  type        = string
}

variable "subnet_self_link" {
  type        = string
}

variable "ssh_public_key" {
  type        = string
}

variable "service_account_email" {
  type        = string
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
}

variable "allowed_loki_push_cidrs" {
  description = "CIDR ranges allowed to reach the Loki push/query API (3100). Should cover GKE node subnet and pod IP range, since Alloy pods will connect from pod IPs."
  type        = list(string)
}

variable "allowed_node_exporter_scrape_cidrs" {
  description = "CIDR ranges allowed to scrape node exporter metrics"
  type        = list(string)
}

variable "enable_external_ip" {
  type        = bool
  default     = false
}

variable "tags" {
  type = list(string)

  default = [
    "loki"
  ]
}
