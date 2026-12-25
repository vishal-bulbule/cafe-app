# TechTrapture Café app

Demo app for the TechTrapture DevOps / SRE playlist (Flask + gunicorn, a small café menu).

## Fork this repo / start from a tag

`main` holds the finished state of the whole playlist (Dockerfile, Cloud Build, Cloud Deploy, k8s, Actions). The videos start earlier, so do not code along on `main`. Fork the repo on GitHub first (Fork button, top right), then clone **your fork** at the tag for the video you are watching:

| Video | Start tag | What is in it |
|---|---|---|
| Ep 2, containers from scratch | `ep02-start` | the app only: main.py, menu.py, templates, requirements.txt. No Dockerfile yet, you write it |
| Ep 3, Artifact Registry | `ep03-start` | the app + Dockerfile, .dockerignore, test_main.py, plus payments.py and traffic.py (small helpers used in later episodes) |
| Ep 4, Cloud Build and triggers | `ep04-start` | the app + Dockerfile, .dockerignore, test_main.py. No cloudbuild.yaml yet, you write it |
| Ep 5, first web app on GKE | `ep05-start` | the same files as Ep 3. cafe-web.yaml is typed in the video |
| Ep 6, Cloud Run with Cloud Build | `ep06-start` | same commit as `ep04-start`: Dockerfile without `--preload`, no cloudbuild.yaml, no python-dateutil. The video adds them |
| Ep 7, Cloud Run with GitHub Actions | `ep07-start` | the finished Ep 6 result: Dockerfile with `--preload`, cloudbuild.yaml with tests, python-dateutil. No .github/workflows yet |
| Ep 8, Cloud Deploy on GKE | `ep08-start` | the app + k8s/ overlays + CI-only cloudbuild.yaml. No skaffold.yaml, clouddeploy.yaml or README yet |
| Ep 10, DevSecOps | `ep10-start` | the finished Ep 8 result: k8s/, skaffold.yaml, clouddeploy.yaml and cloudbuild.yaml with the release step |
| Ep 11, SRE and error budgets | `ep11-start` | Ep 10 files + setup.sh, cloudbuild-run.yaml, traffic.py and loyalty.diff. main.py is still the version before the slow change |

```bash
git clone --branch ep02-start https://github.com/YOUR_GITHUB_USER/cafe-app
cd cafe-app
git switch -c my-work      # a tag checkout is detached; this gives you a branch to commit and push on
```

Use the tag from the table for your video instead of `ep02-start` (for Ep 9, Terraform, fork `cafe-infra` instead and use its `ep09-start` tag). In Ep 11 the video shows `git clone -b ep11-slo`; use `--branch ep11-start` instead, so `loyalty.diff` still applies. If you only want to read the code, a clone without `--branch` gives you `main`.

# Secrets this app needs

Every place needs the secret `cafe-payment` (key `key`): dev, staging, prod.
Create it before the first release to a new place.
