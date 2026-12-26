"""Pretend customers: a steady stream of orders, so the graphs have something to show."""
import json
import os
import random
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

URL = os.environ["CAFE_URL"]
PER_SECOND = float(os.environ.get("ORDERS_PER_SECOND", "2"))
ASK = "http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/identity?audience="
_token = {"value": "", "at": 0.0}


def auth_headers():
    """Our café is private: the job proves who it is with its service account's ID token."""
    if time.time() - _token["at"] > 1800:
        ask = urllib.request.Request(ASK + URL, headers={"Metadata-Flavor": "Google"})
        _token["value"] = urllib.request.urlopen(ask, timeout=3).read().decode()
        _token["at"] = time.time()
    return {"Authorization": f"Bearer {_token['value']}"}


def read_menu():
    req = urllib.request.Request(f"{URL}/api/menu", headers=auth_headers())
    return json.load(urllib.request.urlopen(req, timeout=10))


def one_order(item):
    body = json.dumps({"item": item, "qty": random.randint(1, 3)}).encode()
    req = urllib.request.Request(f"{URL}/order", data=body,
                                 headers={"Content-Type": "application/json", **auth_headers()})
    try:
        urllib.request.urlopen(req, timeout=5).read()
    except (urllib.error.URLError, OSError):
        pass


# The menu is read once at the start, so almost every request is an order.
items = read_menu()
print("Customers order from:", items, flush=True)
with ThreadPoolExecutor(max_workers=50) as customers:
    while True:
        # Every round orders each item once, in a new order.
        for item in random.sample(items, len(items)):
            customers.submit(one_order, item)
            time.sleep(1 / PER_SECOND)
