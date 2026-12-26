# Runbook: café orders are failing

You are here because the alert **capstone-5xx** fired.

1. **How bad is it?** Cloud Run > capstone-prod > Metrics. What share of requests is 5xx?
2. **Did we just ship something?** Cloud Deploy > cafe-capstone. Was there a rollout to prod in the last 30 minutes?
   Yes: menu (three dots) > **Roll back release**. First stop the pain, then find the reason.
3. **What does the error say?** Logs Explorer:
   `resource.type="cloud_run_revision" resource.labels.service_name="capstone-prod" severity=ERROR`

When it's over: write the postmortem within 2 days.
