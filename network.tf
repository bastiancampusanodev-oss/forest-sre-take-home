resource "google_compute_network" "staging" {
  name                    = "forest-staging-vpc"
  auto_create_subnetworks = false

  depends_on = [google_project_service.required]
}

resource "google_compute_subnetwork" "staging" {
  name          = "forest-staging-subnet"
  ip_cidr_range = "10.20.0.0/24"
  region        = var.region
  network       = google_compute_network.staging.id
}

resource "google_compute_global_address" "private_services" {
  name          = "forest-staging-private-services"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.staging.id
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.staging.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_services.name]

  depends_on = [google_project_service.required]
}

resource "google_vpc_access_connector" "cloud_run" {
  name          = "forest-staging-vpc-conn"
  region        = var.region
  network       = google_compute_network.staging.name
  ip_cidr_range = "10.8.0.0/28"
  min_instances = 2
  max_instances = 3

  depends_on = [google_project_service.required]
}
