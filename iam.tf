resource "google_service_account" "api" {
  account_id   = "forest-api-sa-staging"
  display_name = "Forest API staging runtime"
}

resource "google_project_iam_member" "api_cloud_sql_client" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.api.email}"
}

resource "google_pubsub_topic_iam_member" "api_publisher" {
  topic  = google_pubsub_topic.events.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${google_service_account.api.email}"
}

resource "google_service_account" "cicd" {
  account_id   = "forest-cicd-sa"
  display_name = "Forest staging CI/CD"
}

resource "google_service_account_iam_member" "cicd_use_api_sa" {
  service_account_id = google_service_account.api.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.cicd.email}"
}
