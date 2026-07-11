variable "region" {
  type = string
}

variable "zone" {
  type = string
}

variable "name" {
  type    = string
}

variable "network" {
  type = string
}

variable "subnetwork" {
  type = string
}

variable "machine_type" {
  default = "e2-small"
}

variable "disk_size" {
  default = 15
}

variable "disk_type" {
  default = "pd-balanced"
}

variable "image" {
  default = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2404-lts-amd64"
}

variable "subnet_self_link" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "service_account_email" {
  type = string
}

# VPN clients connect from anywhere on the internet, so this is normally 0.0.0.0/0.
# Narrow it down if you only ever connect from known IPs.
variable "allowed_vpn_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "allowed_ssh_cidrs" {
  type = list(string)
}

variable "tags" {
  type    = list(string)
  default = ["openvpn"]
}
