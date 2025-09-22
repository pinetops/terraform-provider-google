# Example: AlloyDB Instance with C4A ARM Single CPU Configuration
# This example demonstrates how to create an AlloyDB instance using 
# Google's C4A ARM-based Axion processors with a single vCPU configuration.
#
# C4A machines are now available from 1 vCPU up to 72 vCPUs, 
# making them suitable for both small and large workloads.

resource "google_alloydb_cluster" "main" {
  cluster_id = "alloydb-c4a-example"
  location   = "us-central1"  # Check C4A availability in your region
  
  network_config {
    network = google_compute_network.default.id
  }
  
  initial_user {
    password = "change-me-please-${random_id.db_password_suffix.hex}"
  }

  deletion_protection = false  # Set to true in production
}

resource "google_alloydb_instance" "primary" {
  cluster       = google_alloydb_cluster.main.name
  instance_id   = "primary-instance"
  instance_type = "PRIMARY"

  # C4A ARM-based machine configuration with single CPU
  machine_config {
    cpu_count    = 1
    machine_type = "c4a-highmem-1"
  }

  depends_on = [google_service_networking_connection.vpc_connection]
}

# Network configuration
resource "google_compute_network" "default" {
  name                    = "alloydb-network"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "default" {
  name          = "alloydb-subnet"
  ip_cidr_range = "10.0.0.0/24"
  network       = google_compute_network.default.id
  region        = "us-central1"
}

resource "google_compute_global_address" "private_ip_alloc" {
  name          = "alloydb-cluster-ip-range"
  address_type  = "INTERNAL"
  purpose       = "VPC_PEERING"
  prefix_length = 16
  network       = google_compute_network.default.id
}

resource "google_service_networking_connection" "vpc_connection" {
  network                 = google_compute_network.default.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_alloc.name]
}

resource "random_id" "db_password_suffix" {
  byte_length = 4
}

# Outputs
output "instance_name" {
  value = google_alloydb_instance.primary.name
}

output "instance_ip" {
  value = google_alloydb_instance.primary.ip_address
}

output "cluster_name" {
  value = google_alloydb_cluster.main.name
}