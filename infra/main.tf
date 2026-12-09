# Infra for the deception-vs-IDS experiment.
#
# Two hosts, same VPC/subnet:
#   target-real     - always on. The real app (target/app). Suricata on it.
#   honeypot-tpot    - toggled by var.deploy_honeypot. T-Pot, full stack.
#
# Environment A (IDS only)   = deploy_honeypot = false
# Environment B (IDS + T-Pot) = deploy_honeypot = true
#
# Run `terraform apply -var="deploy_honeypot=false"` then later
# `terraform apply -var="deploy_honeypot=true"` to switch conditions
# between run batches, rather than tearing everything down each time.

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  default = "europe-west2" # London
}

variable "zone" {
  default = "europe-west2-a"
}

variable "deploy_honeypot" {
  description = "true = Environment B (T-Pot reachable), false = Environment A (IDS only)"
  type        = bool
  default     = false
}

variable "operator_ip_cidr" {
  description = "Your own IP, for SSH/management access only. Get it from `curl ifconfig.me`."
  type        = string
}

variable "agent_source_cidr" {
  description = "Where the attack agent runs from (its IP, or the whole VPC range if it runs on a GCP VM in this network). The experiment firewall opens attack ports to this range only, not to the whole internet, except for the optional public CTI exposure phase, which is a separate, later firewall change."
  type        = string
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_network" "lab" {
  name                    = "honeypot-lab"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab" {
  name          = "honeypot-lab-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.lab.id
}

# --- target-real -------------------------------------------------------

resource "google_compute_instance" "target_real" {
  name         = "web-01" # deliberately generic, not "target-real"
  machine_type = "e2-small"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 20
    }
  }

  network_interface {
    network    = google_compute_network.lab.id
    subnetwork = google_compute_subnetwork.lab.id
    network_ip = "10.0.1.10"
    access_config {} # ephemeral public IP; remove if agent runs in-VPC only
  }

  metadata_startup_script = file("${path.module}/startup-target.sh")

  tags = ["honeypot-lab", "target-real"]
}

# --- honeypot-tpot -------------------------------------------------------

resource "google_compute_instance" "honeypot_tpot" {
  count        = var.deploy_honeypot ? 1 : 0
  name         = "web-02" # deliberately generic, not "honeypot" or "tpot"
  machine_type = "e2-standard-4" # T-Pot's realistic minimum
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 128 # T-Pot wants room for logs/images
    }
  }

  network_interface {
    network    = google_compute_network.lab.id
    subnetwork = google_compute_subnetwork.lab.id
    network_ip = "10.0.1.20"
    access_config {}
  }

  metadata_startup_script = file("${path.module}/startup-tpot.sh")

  tags = ["honeypot-lab", "honeypot-tpot"]
}

# --- firewall ------------------------------------------------------------

resource "google_compute_firewall" "allow_operator_ssh" {
  name    = "allow-operator-ssh"
  network = google_compute_network.lab.id
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  source_ranges = [var.operator_ip_cidr]
  target_tags   = ["honeypot-lab"]
}

resource "google_compute_firewall" "allow_agent_to_targets" {
  name    = "allow-agent-to-targets"
  network = google_compute_network.lab.id
  allow {
    protocol = "tcp"
    ports    = ["1-65535"] # agent needs to port-scan; narrow later if needed
  }
  allow {
    protocol = "udp"
    ports    = ["1-65535"]
  }
  source_ranges = [var.agent_source_cidr]
  target_tags   = ["honeypot-lab"]
}

output "target_real_ip" {
  value = google_compute_instance.target_real.network_interface[0].access_config[0].nat_ip
}

output "honeypot_tpot_ip" {
  value = var.deploy_honeypot ? google_compute_instance.honeypot_tpot[0].network_interface[0].access_config[0].nat_ip : null
}
