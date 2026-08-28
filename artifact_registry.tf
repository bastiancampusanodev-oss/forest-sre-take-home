resource "google_artifact_registry_repository" "staging" {
  location      = var.region
  repository_id = "forest-staging"
  description   = "Docker images for Forest staging"
  format        = "DOCKER"

  depends_on = [google_project_service.required]
}

resource "google_artifact_registry_repository_iam_member" "cicd_writer" {
  project    = var.project_id
  location   = google_artifact_registry_repository.staging.location
  repository = google_artifact_registry_repository.staging.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.cicd.email}"
}
