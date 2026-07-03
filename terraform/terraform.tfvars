project_id      = "terraform-lab-498711"
region          = "us-central1"
zone            = "us-central1-a"
cluster_name = "dev-logic-cluster"
environment     = "dev"
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDF/Ze1RmXU0zvhcTbBLqNnLLwsjzcfesEHuPEsWPMus1tIBSM0KFN0XIjSqvnTupPA0sRhetM+YLaAsuJJF1UUzW4ihM//+LPuYbYXZc0vxbVo1Yf7FfyimsbaCCtZgX9peld9Ye365Gqhq2XccJlGilzi2QKi27KLttcfeMl7z6WgA6nytB82kcEfDo3NLOlMtmEz82oYiPZI2XbIIUoKgSLRpoPfTgxj6pvu1+ukFxjsW/DDRJePQlHjaZJG+kPFrzNDeS7Er7mSQWWvFASAhkT0mWo5KvG5Vt2cVmYBLlPnk8D6OcH0Tem9TngWgfVg98oqS+kyYLVIy49JwQhUcjuBJLhVx6Zjll9Y7KXaZX/xWWQQr8zU40R/TknyxiLk96wVggFbIVbxo3uqX8qgld3FRRDGdsOzHLxuiZ43jLU3kUIGLywZ4stWDLDPPrBCTKASitSEpsdkHQb3EO90HgF8d9a3JoUTiOCuuF4oEd/TnVhlVtX+nvfvTmQIksahQaKGijuT4DmTBeEQMJC8sV6GyLqiy1lrsbp2fm8CmGhphFfy7qFIRnOIzYo7YQd8gSm2xanzWvSy6TtQgUGzGvIT18PFr0qBjr+cH9kebNMQWVKthqGFGIjn2S32TRB6jKJo3D9l/VjReOOXKm0f6Ihr9e8s2n3u0zKTcTfXBw== gcp-logic"

###

##############################
# Networking
##############################

network    = "dev-logic-vpc"
subnetwork = "dev-logic-subnet"
subnet_cidr = "10.0.0.0/20"


zones = [
  "us-central1-a",
  "us-central1-b"
]

pods_range_name = "logic-pods"
pods_range_cidr = "10.10.0.0/16"
services_range_name = "logic-services"
services_range_cidr = "10.20.0.0/20"

##############################
# Cluster
##############################

enable_private_nodes = true

release_channel = "REGULAR"

master_authorized_networks = [
  {
    cidr_block = "10.0.0.0/20"
    display_name = "bastion"
  }
]

##############################
# Node Pool (per node_locations)
##############################

node_pools = [
  {
    name               = "general"
    machine_type       = "e2-standard-2"
    node_locations     = "us-central1-a,us-central1-b"
    initial_node_count = 2 # do not change
    min_count          = 1
    max_count          = 2
    disk_size_gb       = 40
    disk_type          = "pd-balanced"
    image_type         = "COS_CONTAINERD"
    auto_repair        = true
    auto_upgrade       = true
    preemptible        = false
  }
]

##############################
# Cluster Autoscaler
##############################

cluster_autoscaling = {
  enabled = false
  cpu_min = 0
  cpu_max = 0
  memory_min = 0
  memory_max = 0
}

artifact_registry_services = {
  frontend = {
    description = "Logic Frontend web application images"
  }

  backend = {
    description = "Logic Backend API service images"
  }
}