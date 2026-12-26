# A shelf for container images.
resource "google_artifact_registry_repository" "images" {
  repository_id = "capstone"
  location      = var.region
  format        = "DOCKER"
}

# Source code on its way to Cloud Build and Cloud Deploy.
resource "google_storage_bucket" "source" {
  name                        = "capstone-source-${var.project_id}"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = true
}

# Three jobs, three identities.
resource "google_service_account" "run" {
  account_id   = "capstone-run"
  display_name = "Runs the café"
}

resource "google_service_account" "build" {
  account_id   = "capstone-build"
  display_name = "Builds images"
}

resource "google_service_account" "deploy" {
  account_id   = "capstone-deploy"
  display_name = "Deploys to Cloud Run"
}

# The builder: write logs, read the source, push images.
resource "google_project_iam_member" "build_logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = google_service_account.build.member
}

resource "google_storage_bucket_iam_member" "build_source" {
  bucket = google_storage_bucket.source.name
  role   = "roles/storage.admin"
  member = google_service_account.build.member
}

resource "google_artifact_registry_repository_iam_member" "build_push" {
  repository = google_artifact_registry_repository.images.name
  location   = var.region
  role       = "roles/artifactregistry.writer"
  member     = google_service_account.build.member
}

# The deployer: run Cloud Deploy's jobs, change Cloud Run, start the café as capstone-run.
resource "google_project_iam_member" "deploy" {
  for_each = toset(["roles/clouddeploy.jobRunner", "roles/run.developer"])
  project  = var.project_id
  role     = each.value
  member   = google_service_account.deploy.member
}

# Cloud Run checks that whoever deploys an image may also read it.
resource "google_artifact_registry_repository_iam_member" "deploy_pull" {
  repository = google_artifact_registry_repository.images.name
  location   = var.region
  role       = "roles/artifactregistry.reader"
  member     = google_service_account.deploy.member
}

resource "google_service_account_iam_member" "deploy_as_run" {
  service_account_id = google_service_account.run.name
  role               = "roles/iam.serviceAccountUser"
  member             = google_service_account.deploy.member
}

# Two cafés, both private. They start with Google's hello image.
resource "google_cloud_run_v2_service" "cafe" {
  for_each            = toset(["capstone-staging", "capstone-prod"])
  name                = each.value
  location            = var.region
  deletion_protection = false # only for a demo; keep it true in production

  template {
    service_account = google_service_account.run.email
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"
    }
  }

  # Terraform owns the service. The pipeline owns the version that runs on it.
  lifecycle {
    ignore_changes = [template, traffic, client, client_version, annotations, labels]
  }
}

# Who may order: the pretend customers, and me.
resource "google_cloud_run_v2_service_iam_member" "customers" {
  for_each = google_cloud_run_v2_service.cafe
  name     = each.value.name
  location = var.region
  role     = "roles/run.invoker"
  member   = google_service_account.run.member
}

resource "google_cloud_run_v2_service_iam_member" "me" {
  for_each = google_cloud_run_v2_service.cafe
  name     = each.value.name
  location = var.region
  role     = "roles/run.invoker"
  member   = "user:${var.oncall_email}"
}
