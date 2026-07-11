variable "name" {
    type = string
}

variable "region" {
    type = string
}

variable "zone" {
    type = string
}

variable "service_account_email" {
  type = string
}

variable "network" {
type = string
}

variable "subnetwork" {
    type = string
}

variable "subnet_self_link" {
  type = string
}

variable "machine_type" {
  default = "e2-small"
}

variable "disk_size" {
  default = 20
}

variable "disk_type" {
  default = "pd-balanced"
}

variable "image" {
  default = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2404-lts-amd64"
}

variable "ssh_public_key" {
  type = string
}

variable "allowed_ssh_cidrs" {
  type = list(string)
}

variable "tags" {
  type = list(string)

  default = [
    "bastion"
  ]
}

variable "enable_external_ip" {
  description = "Whether to assign a public IP. Set false once VPN/IAP access is confirmed working."
  type        = bool
  default     = false
}