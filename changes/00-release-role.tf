# The builder may create releases, and hand them to the deployer.
resource "google_project_iam_member" "build_release" {
  project = var.project_id
  role    = "roles/clouddeploy.releaser"
  member  = google_service_account.build.member
}

resource "google_service_account_iam_member" "build_as_deploy" {
  service_account_id = google_service_account.deploy.name
  role               = "roles/iam.serviceAccountUser"
  member             = google_service_account.build.member
}
