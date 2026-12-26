# TechTrapture Café: a DevOps project on Google Cloud, end to end

Terraform, Cloud Build, Cloud Deploy, an alert, an SLO and one real incident, on Cloud Run.

You need a Google Cloud project with billing, the Owner role on it, and `gcloud`, `git` and Terraform 1.10 or newer.

1. Sign in and choose your project:
   ```bash
   gcloud auth login
   export PROJECT_ID=your-project-id
   gcloud config set project $PROJECT_ID
   export GOOGLE_OAUTH_ACCESS_TOKEN=$(gcloud auth print-access-token)   # for Terraform, lasts one hour
   ```
2. Replace `tt-kc-dev` with your project ID in `terraform/versions.tf`, `terraform/variables.tf`, `clouddeploy.yaml` and `service.yaml`. Put your own email in `terraform/terraform.tfvars`.
3. Run `bash bootstrap.sh`, then `terraform -chdir=terraform init`, `plan` and `apply`.
4. Run `gcloud deploy apply --file=clouddeploy.yaml --region=us-central1`, then `bash ship.sh`.

`changes/` holds the edits made in the video, in order. The first ship fails until you copy `changes/00-release-role.tf` to `terraform/release-role.tf` and apply it.

Clean up with `bash teardown.sh`. The SLO was made in the console, so delete it there: Monitoring > SLOs > capstone-prod.
