output "cloud_run_url" {
  description = "Public URL of the staging API."
  value       = google_cloud_run_v2_service.api.uri
}

output "db_connection_name" {
  description = "Cloud SQL connection name."
  value       = google_sql_database_instance.postgres.connection_name
}

output "pubsub_topic_id" {
  description = "Fully-qualified Pub/Sub topic ID."
  value       = google_pubsub_topic.events.id
}

output "alert_policy_name" {
  description = "Cloud Monitoring 5xx alert policy resource name."
  value       = google_monitoring_alert_policy.cloud_run_5xx_rate.name
}
