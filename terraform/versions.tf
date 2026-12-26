terraform {
  required_version = ">= 1.10"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }

  backend "gcs" {
    # Use your own bucket here. A backend can not read variables.
    bucket = "tt-kc-dev-capstone-tfstate"
    prefix = "cafe"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region

  # Cloud Deploy replaces the labels on a service, so Terraform should not add its own.
  add_terraform_attribution_label = false
}
