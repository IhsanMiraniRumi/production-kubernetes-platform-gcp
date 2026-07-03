terraform {
  backend "gcs" {
    bucket = "terraform-state-terraform-lab-498711"
    prefix = "logic"
  }
}