# TechTrapture Café app

Demo app for the TechTrapture DevOps / SRE playlist (Flask + gunicorn, a small café menu).

## Fork this repo / start from a tag

`main` holds the finished state of the whole playlist (Dockerfile, Cloud Build, Cloud Deploy, k8s, Actions). The videos start earlier, so do not code along on `main`. Fork the repo on GitHub first (Fork button, top right), then clone **your fork** at the tag for the video you are watching:

| Video | Start tag | What is in it |
|---|---|---|
| Ep 2, containers from scratch | `ep02-start` | the app only: main.py, menu.py, templates, requirements.txt. No Dockerfile yet, you write it |
| Ep 4, Cloud Build and triggers | `ep04-start` | the app + Dockerfile, .dockerignore, test_main.py. No cloudbuild.yaml yet, you write it |

```bash
git clone --branch ep02-start https://github.com/YOUR_GITHUB_USER/cafe-app
cd cafe-app
git switch -c my-work      # a tag checkout is detached; this gives you a branch to commit and push on
```

Use `ep04-start` instead of `ep02-start` for Ep 4. If you only want to read the code, a clone without `--branch` gives you `main`.

# Secrets this app needs

Every place needs the secret `cafe-payment` (key `key`): dev, staging, prod.
Create it before the first release to a new place.
