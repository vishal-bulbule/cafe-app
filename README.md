# TechTrapture Café: monitoring, logging and alerts on GKE

The starting point of the video "GCP Monitoring and Logging Tutorial with Alerts". It holds the café app and a setup script, nothing else. The dashboard, uptime checks, metric, alerts and log sinks are all made in the video.

## What you need
- A Google Cloud project with billing, selected: `gcloud config set project YOUR_PROJECT_ID`
- `gcloud` (logged in with `gcloud auth login`), `kubectl` and `gke-gcloud-auth-plugin`
- Python 3 for the pretend customers

Your account needs to create GKE clusters, Artifact Registry repositories, log sinks and Monitoring resources (Owner or Editor on a test project is enough). On a new project, the default compute service account must be able to build and pull images. If the build or the pods are refused, give it `roles/cloudbuild.builds.builder`, `roles/artifactregistry.reader` and `roles/container.defaultNodeServiceAccount`.

## Start
```bash
git clone --branch ep14-start https://github.com/YOUR_GITHUB_NAME/cafe-app.git
cd cafe-app
bash setup.sh                                  # about 10 minutes
CAFE_URL=http://EXTERNAL_IP python3 traffic.py # EXTERNAL_IP: kubectl get service cafe-app
```

## Files
| File | What it is |
|---|---|
| `main.py`, `menu.py`, `templates/` | the café: a page, a menu, an order API |
| `payments.py` | the payments service, says yes to every payment |
| `cafe.yaml`, `payments.yaml` | how they run on GKE |
| `setup.sh` | APIs, image, cluster, deploy |
| `traffic.py` | pretend customers, with made-up `example.com` e-mail addresses |
| `failed-orders-filter.txt` | the filter for the log-based metric |
| `failed-orders-by-item.sql` | the BigQuery question about the routed logs |
| `sampling-exclusion.txt` | an exclusion filter that keeps 1 order line in 10 |
| `cleanup.sh` | shows, then deletes, everything the video creates |

`cafe.yaml` sets `LOG_CUSTOMER_EMAIL` to `"true"` on purpose. The video shows why that is a bad idea and turns it off.

## Clean up
The cluster and the load balancer cost money until you delete them.
```bash
bash cleanup.sh           # look first
bash cleanup.sh --delete  # then delete
```
