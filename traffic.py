"""Pretend customers: a steady stream of orders, so the graphs have something to show."""
import json
import os
import random
import subprocess
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

URL = os.environ.get("CAFE_URL", "http://localhost:8080")
PER_SECOND = float(os.environ.get("ORDERS_PER_SECOND", "4"))
AUTH = os.environ.get("CAFE_AUTH") == "gcloud"
_token = {"value": "", "at": 0.0}


def auth_headers():
    if not AUTH:
        return {}
    if time.time() - _token["at"] > 1800:
        _token["value"] = subprocess.run(["gcloud", "auth", "print-identity-token"], capture_output=True, text=True).stdout.strip()
        _token["at"] = time.time()
    return {"Authorization": f"Bearer {_token['value']}"}


def one_order():
    try:
        items = json.load(urllib.request.urlopen(urllib.request.Request(f"{URL}/api/menu", headers=auth_headers()), timeout=3))
        body = json.dumps({"item": random.choice(items), "qty": random.randint(1, 3)}).encode()
        req = urllib.request.Request(f"{URL}/order", data=body, headers={"Content-Type": "application/json", **auth_headers()})
        urllib.request.urlopen(req, timeout=5).read()
    except (urllib.error.URLError, OSError):
        pass


# New customers keep coming even when the café is slow, like in real life.
with ThreadPoolExecutor(max_workers=50) as customers:
    while True:
        customers.submit(one_order)
        time.sleep(1 / PER_SECOND)
