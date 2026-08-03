variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "asia-south1"
}

variable "artifact_repository" {
  type    = string
  default = "hospital-images"
}

variable "gke_cluster_name" {
  type    = string
