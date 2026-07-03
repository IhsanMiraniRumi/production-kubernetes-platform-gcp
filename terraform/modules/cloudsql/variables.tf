variable "project_id" {
    type = string
}

variable "region" {
    type = string
}

variable "network_self_link" {
    type = string
}

variable "instance_name" {
  default = "logic-postgres"
}

variable "database_name" {
  default = "logic"
}

variable "database_user" {
  default = "logic"
}

variable "database_password" {
  sensitive = true
}