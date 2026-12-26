# The bell on the door.
resource "google_monitoring_notification_channel" "oncall" {
  display_name = "capstone-oncall"
  type         = "email"
  labels = {
    email_address = var.oncall_email
  }
}

resource "google_monitoring_alert_policy" "failed_orders" {
  display_name          = "capstone-5xx"
  combiner              = "OR"
  severity              = "CRITICAL"
  notification_channels = [google_monitoring_notification_channel.oncall.id]

  conditions {
    display_name = "Orders are failing in prod"

    condition_threshold {
      filter = join(" AND ", [
        "resource.type=\"cloud_run_revision\"",
        "resource.labels.service_name=\"capstone-prod\"",
        "metric.type=\"run.googleapis.com/request_count\"",
        "metric.labels.response_code_class=\"5xx\"",
      ])
      comparison      = "COMPARISON_GT"
      threshold_value = 0.05 # failed requests per second, about 3 a minute
      duration        = "60s"

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }
    }
  }

  # The runbook travels inside the email.
  documentation {
    subject   = "Café prod: orders are failing"
    mime_type = "text/markdown"
    content   = file("${path.module}/../RUNBOOK.md")
  }
}
