resource "google_cloud_run_v2_service" "api" {
  name     = "forest-api-staging"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"

  template {
    service_account = google_service_account.api.email

    scaling {
      min_instance_count = 0
      max_instance_count = 5
    }

    vpc_access {
      connector = google_vpc_access_connector.cloud_run.id
      egress    = "PRIVATE_RANGES_ONLY"
    }

    containers {
      image = var.initial_api_image

      env {
        name  = "ENV"
        value = "staging"
      }

      # With the private-IP bonus enabled, DB_HOST is the database's private IP.
      # The Cloud SQL connection name is still exported as a required Terraform output.
      env {
        name  = "DB_HOST"
        value = google_sql_database_instance.postgres.private_ip_address
      }

      env {
        name  = "PUBSUB_TOPIC"
        value = google_pubsub_topic.events.id
      }
    }
  }

  depends_on = [
    google_project_service.required,
    google_project_iam_member.api_cloud_sql_client,
    google_pubsub_topic_iam_member.api_publisher,
  ]
}

resource "google_cloud_run_v2_service_iam_member" "public_invoker" {
  project  = var.project_id
  location = google_cloud_run_v2_service.api.location
  name     = google_cloud_run_v2_service.api.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_v2_service_iam_member" "cicd_deployer" {
  project  = var.project_id
  location = google_cloud_run_v2_service.api.location
  name     = google_cloud_run_v2_service.api.name
  role     = "roles/run.developer"
  member   = "serviceAccount:${google_service_account.cicd.email}"
}
