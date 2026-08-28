# Short write-up

## 1. Main reliability risk

The first risk I would focus on is the database because the staging API, and potentially several services, depend on a single small Cloud SQL instance. For staging I am comfortable with `db-f1-micro` and zonal availability because cost matters, but I would make recovery explicit before increasing capacity: verify that automated backups are actually restorable, add a periodic restore test, and define an RPO/RTO for the environment. For production I would move to HA/regional Cloud SQL, enable PITR, use stronger sizing based on observed load, and keep database access private. I would also add SLO-based alerting rather than relying only on infrastructure health.

## 2. Investigating Cloud Run 5xx errors

I would start by checking whether the error increase lines up with a new Cloud Run revision or deployment. Then I would look at request count, 5xx rate, latency and instance/concurrency metrics to understand whether the problem is application-specific or load-related. Next I would inspect structured Cloud Run logs for exceptions, timeouts and request correlation IDs. After that I would check dependencies in the request path: Cloud SQL connection/latency, Pub/Sub publishing failures and any external calls such as Hookdeck/Supabase. I would also check CPU/memory pressure, scaling behaviour and startup failures. If the incident clearly started with a new revision, I would prefer a quick rollback or traffic shift first, then continue the root-cause analysis with service restored.

## 3. Multiple environments without duplicated Terraform

I would extract the reusable resources into modules, for example `modules/api`, `modules/database`, `modules/pubsub` and `modules/network`, and keep thin environment roots such as `environments/staging` and `environments/production`. Each root would pass environment-specific values such as project ID, region, sizing, min/max instances and backup/HA settings into the same modules. I would also keep separate remote state per environment. This avoids copy/paste while still allowing production to have stricter reliability and security settings than staging.

## 4. Secure CI/CD authentication

My preference is Workload Identity Federation. GitHub Actions receives a short-lived OIDC token and exchanges it for short-lived GCP credentials, so there is no long-lived Google service-account private key stored in GitHub. Access can also be restricted by repository, branch or other token attributes. A JSON service-account key is simpler to bootstrap, but it creates a long-lived secret that must be stored, rotated and revoked if leaked. For that reason I would use WIF for the real pipeline and avoid JSON keys unless there is a temporary legacy constraint. The workflow in this repository assumes WIF and only needs the provider identifier configured in GitHub.

## Assumptions

I used `europe-west2` as a placeholder region and `forest-staging` as the placeholder project ID. The private-IP bonus changes `DB_HOST` to the Cloud SQL private IP; the required Cloud SQL connection name is still exported as `db_connection_name`. The assessment is code-reviewed rather than applied, so the bootstrap Cloud Run image remains the requested placeholder and the first successful CI run replaces it with a commit-SHA image from Artifact Registry.
