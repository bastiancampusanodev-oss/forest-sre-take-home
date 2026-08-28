# Forest SRE Take-Home — Staging Infrastructure

Terraform implementation for the Forest Site Reliability Engineer take-home assessment.

## What is included

- Cloud Run API: `forest-api-staging`, public, 0–5 instances
- Cloud SQL PostgreSQL 15: `forest-db-staging`, daily backups with 7 retained backups
- Pub/Sub topic + pull subscription with 7-day retention
- Runtime service account with Cloud SQL Client and topic-level Pub/Sub Publisher access
- Artifact Registry repository and least-privilege CI/CD service account
- GitHub Actions build → push → deploy pipeline using commit-SHA image tags
- Bonus: Cloud Run 5xx >5% / 5-minute alert policy
- Bonus: 16-character minimum DB password validation
- Bonus: Pub/Sub dead-letter topic with max 5 delivery attempts
- Bonus: private Cloud SQL networking through a VPC and Serverless VPC Access connector

## Repository layout

```text
.
├── .github/workflows/deploy.yml
├── Dockerfile
├── README.md
├── WRITEUP.md
├── apis.tf
├── artifact_registry.tf
├── cloudrun.tf
├── iam.tf
├── monitoring.tf
├── network.tf
├── outputs.tf
├── providers.tf
├── pubsub.tf
├── sql.tf
├── terraform.tfvars.example
├── variables.tf
└── versions.tf
```

## Local review

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -var='db_password=a-strong-staging-password'
```

A real project is not required for the assessment. If applied to GCP, the caller also needs permission to enable the listed APIs and create the resources.

## CI/CD

The workflow runs on pushes to `main`. It authenticates with GitHub OIDC / GCP Workload Identity Federation, builds the placeholder container, pushes it to:

```text
europe-west2-docker.pkg.dev/forest-staging/forest-staging/api:<git-sha>
```

and deploys that exact immutable tag to `forest-api-staging`. GitHub Actions fails fast, so deployment does not run if build or push fails.

For a real repository, configure the GitHub secret `GCP_WORKLOAD_IDENTITY_PROVIDER` with the WIF provider resource name. No service-account JSON key is required.

See [WRITEUP.md](WRITEUP.md) for the requested short answers and assumptions.
