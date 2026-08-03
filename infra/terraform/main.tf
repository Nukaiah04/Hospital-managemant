locals {
  services = [
    "artifactregistry.googleapis.com",
    "cloudbuild.googleapis.com",
    "container.googleapis.com",
    "secretmanager.googleapis.com"
  ]
}

resource "google_project_service" "required" {
  for_each           = toset(local.services)
  service            = each.value
  disable_on_destroy = false
}

resource "google_artifact_registry_repository" "hospital_images" {
  location      = var.region
  repository_id = var.artifact_repository
  format        = "DOCKER"
  depends_on    = [google_project_service.required]
}

resource "google_container_cluster" "hospital" {
  name             = var.gke_cluster_name
  location         = var.region
  enable_autopilot = true
  release_channel { channel = "REGULAR" }
  ip_allocation_policy {}
  depends_on = [google_project_service.required]
}

resource "google_service_account" "cloudbuild_deployer" {
  account_id   = "hospital-cloudbuild"
  display_name = "Hospital Cloud Build deployer"
}

resource "google_project_iam_member" "cloudbuild_artifact_writer" {
  project = var.project_id
  role    = "roles/artifactregistry.writer"
  member  = "serviceAccount:${google_service_account.cloudbuild_deployer.email}"
}

resource "google_project_iam_member" "cloudbuild_gke_developer" {
  project = var.project_id
  role    = "roles/container.developer"
  member  = "serviceAccount:${google_service_account.cloudbuild_deployer.email}"
}

resource "google_project_iam_member" "cloudbuild_secret_accessor" {
  project = var.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${google_service_account.cloudbuild_deployer.email}"
}
