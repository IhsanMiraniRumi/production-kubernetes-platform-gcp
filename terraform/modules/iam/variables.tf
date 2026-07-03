variable "project_id" {
  type = string
}

variable "account_id" {
  type = string
}

variable "display_name" {
  type = string
}

variable "roles" {
  description = "IAM roles to assign to the service account"
  type        = list(string)
}