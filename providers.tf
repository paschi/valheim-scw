terraform {
  required_providers {
    scaleway = {
      source  = "opentofu/scaleway"
      version = "~> 2.96.0"
    }
  }
}

provider "scaleway" {
  project_id = var.scaleway_project_id
  region     = var.scaleway_region
  zone       = var.scaleway_zone
  access_key = var.scaleway_access_key
  secret_key = var.scaleway_secret_key
}
