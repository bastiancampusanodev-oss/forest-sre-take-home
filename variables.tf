variable "project_id" {
  description = "GCP project ID used for the staging environment."
  type        = string
  default     = "forest-staging"
}

variable "region" {
  description = "Primary GCP region."
  type        = string
  default     = "europe-west2"
}

variable "db_password" {
  description = "Password for the Cloud SQL app user."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 16
    error_message = "db_password must be at least 16 characters long."
  }
}

variable "initial_api_image" {
  description = "Bootstrap image requested by the assessment. CI/CD replaces it with commit-SHA images from Artifact Registry."
  type        = string
  default     = "gcr.io/forest-staging/api:latest"
}
