"""Pretend customers: a steady stream of orders, so the graphs have something to show."""
import json
import os
import random
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

URL = os.environ.get("CAFE_URL", "http://localhost:8080").rstrip("/")
PER_SECOND = float(os.environ.get("ORDERS_PER_SECOND", "2"))


def one_order():
    try:
        with urllib.request.urlopen(f"{URL}/api/menu", timeout=3) as reply:
            items = json.load(reply)
        order = {"item": random.choice(items), "qty": random.randint(1, 3),
                 "email": f"customer{random.randint(1, 500)}@example.com"}
        req = urllib.request.Request(f"{URL}/order", data=json.dumps(order).encode(),
                                     headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=5) as reply:
            print("ok    ", json.load(reply)["order_id"], order["item"], flush=True)
    except urllib.error.HTTPError as err:
        print("FAILED", err.code, flush=True)
    except (urllib.error.URLError, OSError) as err:
        print("FAILED", err, flush=True)


# New customers keep coming even when the café is slow, like in real life.
if __name__ == "__main__":
    with ThreadPoolExecutor(max_workers=50) as customers:
        while True:
            customers.submit(one_order)
            time.sleep(1 / PER_SECOND)
