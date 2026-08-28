# Short write-up

## 1. Main reliability risk

My main concern is Cloud SQL because the API depends on a single small database instance. For staging, `db-f1-micro` and zonal availability are acceptable for cost, but I would first verify backups with periodic restore tests and define an RPO/RTO. For production I would use regional HA, enable PITR, and size the database from observed load.

## 2. Investigating Cloud Run 5xx errors

I would first check whether the 5xx increase matches a new Cloud Run revision. Then I would review request rate, error rate, latency, instance count and concurrency, followed by logs for exceptions, timeouts and startup failures. Next I would check dependencies such as Cloud SQL, Pub/Sub, Hookdeck and Supabase, plus CPU/memory pressure and scaling behaviour. If the problem clearly started with a new revision, I would roll back or shift traffic first, then continue the root-cause analysis.

## 3. Multiple environments

I would extract reusable resources into Terraform modules and keep thin roots such as `environments/staging` and `environments/production`. Each environment would pass its own project, region, sizing, scaling and HA settings and use separate remote state. This avoids duplication while allowing production to have stricter reliability settings.

## 4. CI/CD authentication

I would use Workload Identity Federation. GitHub Actions can exchange its OIDC token for short-lived GCP credentials, so no long-lived service-account key is stored in GitHub. A JSON key is simpler to bootstrap, but it must be stored, rotated and revoked if leaked. WIF is safer and can restrict trust by repository or branch.

## Assumptions

I used `europe-west2` and `forest-staging` as placeholders. Since I implemented the private-IP bonus, `DB_HOST` uses the Cloud SQL private IP; the required connection name is still exported.
