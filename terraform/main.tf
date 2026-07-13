module "apis" {
  source = "./modules/apis"

  project_id = var.project_id
}

module "network" {

  source     = "./modules/network"
  project_id = var.project_id

  region = var.region

  network    = var.network
  subnetwork = var.subnetwork

  subnet_cidr = var.subnet_cidr

  pods_range_name = var.pods_range_name
  pods_range_cidr = var.pods_range_cidr

  services_range_name = var.services_range_name
  services_range_cidr = var.services_range_cidr
}

module "cloud_nat" {

  source = "./modules/cloud-nat"

  project_id = var.project_id

  region = var.region

  router_name = var.router_name
  nat_name    = var.nat_name

  network = module.network.network_name

  depends_on = [
    module.network
  ]
}

module "gke_node_sa" {
  source = "./modules/iam"

  project_id = var.project_id

  account_id   = "gke-node-sa"
  display_name = "GKE Node Service Account"

  roles = [
    "roles/artifactregistry.reader",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/stackdriver.resourceMetadata.writer"
  ]
}

module "gke" {
  source = "./modules/gke"

  project_id   = var.project_id
  cluster_name = var.cluster_name
  region       = var.region
  zones        = var.zones

  network           = module.network.network_name
  subnetwork        = module.network.subnetwork_name
  ip_range_pods     = module.network.pods_range_name
  ip_range_services = module.network.services_range_name

  gke_node_service_account = module.gke_node_sa.email

  node_pools = var.node_pools

  cluster_autoscaling        = var.cluster_autoscaling
  enable_private_nodes       = var.enable_private_nodes
  master_authorized_networks = var.master_authorized_networks
  release_channel            = var.release_channel

  depends_on = [
    module.apis,
    module.network
  ]
}

module "bastion_sa" {
  source = "./modules/iam"

  project_id = var.project_id

  account_id   = "bastion-sa"
  display_name = "Bastion Service Account"

  roles = [
    "roles/container.admin",
    "roles/logging.viewer",
    "roles/monitoring.viewer"
  ]
}

module "bastion" {
  source = "./modules/bastion"

  name   = "logic-bastion"
  region = var.region
  zone   = var.zones[0]

  network          = module.network.network_name
  subnetwork       = module.network.subnetwork_name
  subnet_self_link = module.network.subnetwork_self_link

  ssh_public_key = var.ssh_public_key

  service_account_email = module.bastion_sa.email

  allowed_ssh_cidrs = [
    "10.0.0.0/20",
  ]

  depends_on = [
    module.apis,
    module.network,
    module.bastion_sa
  ]
}

module "build_sa" {
  source = "./modules/iam"

  project_id = var.project_id

  account_id   = "build-server-sa"
  display_name = "Build Server Service Account"

  roles = [
    "roles/container.developer",
    "roles/artifactregistry.writer",
    "roles/secretmanager.secretAccessor"
  ]
}

module "build" {
  source = "./modules/build"

  name   = "logic-build"
  region = var.region
  zone   = var.zones[0]

  network          = module.network.network_name
  subnetwork       = module.network.subnetwork_name
  subnet_self_link = module.network.subnetwork_self_link

  ssh_public_key = var.ssh_public_key

  service_account_email = module.build_sa.email

  allowed_ssh_cidrs = [
    "10.0.0.0/20",
  ]

  tags = [
    "build"
  ]

  depends_on = [
    module.network,
    module.build_sa
  ]
}

module "artifact_registry_services" {
  source   = "./modules/artifacts-registry"
  for_each = var.artifact_registry_services

  project_id    = var.project_id
  region        = var.region
  repository_id = "${each.key}-repo"
  description   = each.value.description
  labels        = merge(var.labels, { service = each.key })

  depends_on = [module.apis]
}

module "cloudsql" {

  source = "./modules/cloudsql"

  project_id = var.project_id
  region     = var.region

  network_self_link = module.network.network_self_link

  instance_name = "logic-postgres"

  database_name = "logic"

  database_user = "logic"

  database_password = var.postgres_password

  depends_on = [
    module.network,
    module.apis
  ]
}

module "openvpn_sa" {
  source = "./modules/iam"

  project_id = var.project_id

  account_id   = "openvpn-sa"
  display_name = "OpenVPN Server Service Account"

  roles = [
    "roles/logging.logWriter",
    "roles/monitoring.viewer"
  ]
}

module "openvpn" {
  source = "./modules/openvpn"

  region     = var.region
  zone       = var.zones[0]
  name = "logic-openvpn"

  network          = module.network.network_name
  subnetwork       = module.network.subnetwork_name
  subnet_self_link = module.network.subnetwork_self_link

  ssh_public_key = var.ssh_public_key

  service_account_email = module.openvpn_sa.email

  allowed_ssh_cidrs = ["0.0.0.0/0"]
  allowed_vpn_cidrs = ["0.0.0.0/0"]

  depends_on = [
    module.apis,
    module.network,
    module.openvpn_sa
  ]
}

module "loki_sa" {
  source = "./modules/iam"

  project_id = var.project_id

  account_id   = "loki-sa"
  display_name = "Loki Server Service Account"

  roles = [
    "roles/logging.logWriter",
    "roles/monitoring.viewer"
  ]
}

module "loki" {
  source = "./modules/loki"

  region     = var.region
  zone       = var.zones[0]
  name = "logic-loki"

  network          = module.network.network_name
  subnetwork       = module.network.subnetwork_name
  subnet_self_link = module.network.subnetwork_self_link

  ssh_public_key = var.ssh_public_key

  service_account_email = module.loki_sa.email

  allowed_ssh_cidrs = [
    "10.0.0.0/20",
  ]
  allowed_loki_push_cidrs = [
    var.subnet_cidr,       # GKE node IPs
    var.pods_range_cidr    # GKE pod IPs (Alloy pods push from here)
  ]

  allowed_node_exporter_scrape_cidrs = [
    var.subnet_cidr,
    var.pods_range_cidr
  ]

  tags = ["loki"]

  depends_on = [
    module.apis,
    module.network,
    module.loki_sa
  ]
}