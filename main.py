"""TechTrapture Café: a small ordering app."""
import json
import os
import sys
import time
import urllib.request
import uuid
from datetime import datetime

from dateutil import tz

from flask import Flask, Response, jsonify, render_template, request
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

from menu import MENU, PRICES, order_total

VERSION = os.environ.get("APP_VERSION", "dev")
APP_ENV = os.environ.get("APP_ENV", "local")
PAYMENTS_URL = os.environ.get("PAYMENTS_URL", "")

app = Flask(__name__)

ORDERS = Counter("cafe_orders_total", "Orders received", ["status"])
ORDER_SECONDS = Histogram(
    "cafe_order_seconds", "Time to handle one order",
    buckets=[0.05, 0.1, 0.25, 0.5, 1, 2, 5],
)


def log(severity, message, **fields):
    """One JSON line per event. Cloud Logging reads severity and message by itself."""
    print(json.dumps({"severity": severity, "message": message, "version": VERSION, **fields}),
          file=sys.stdout, flush=True)


def loyalty_points(amount):
    """New: check the customer's last orders, one at a time."""
    points = amount // 10
    for _ in range(10):
        time.sleep(0.08)      # one slow lookup for every old order
    return points


def take_payment(order_id, amount):
    """Ask the payments service. No address configured means payment at the counter."""
    if not PAYMENTS_URL:
        return
    body = json.dumps({"order_id": order_id, "amount": amount}).encode()
    req = urllib.request.Request(PAYMENTS_URL, data=body, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=2) as reply:
        reply.read()


def open_now():
    """The café is open from 8 in the morning till 11 at night, Pune time."""
    hour = datetime.now(tz.gettz("Asia/Kolkata")).hour
    return 8 <= hour < 23


@app.get("/")
def home():
    return render_template("index.html", menu=MENU, prices=PRICES, version=VERSION, env=APP_ENV,
                           open_now=open_now())


@app.get("/api/menu")
def menu():
    return jsonify(MENU)


@app.get("/healthz")
def healthz():
    return "ok"


@app.get("/metrics")
def metrics():
    return Response(generate_latest(), content_type=CONTENT_TYPE_LATEST)


@app.post("/order")
def order():
    started = time.monotonic()
    data = request.get_json(silent=True) or {}
    item, qty = data.get("item"), data.get("qty", 1)
    order_id = uuid.uuid4().hex[:8]
    if item not in MENU or not isinstance(qty, int) or not 1 <= qty <= 20:
        return jsonify(error="Please order something from the menu"), 400
    try:
        total = order_total(item, qty)
        take_payment(order_id, total)
        loyalty_points(total)
    except Exception as err:
        ORDERS.labels(status="error").inc()
        log("ERROR", f"Order failed: {type(err).__name__}: {err}", order_id=order_id, item=item)
        return jsonify(error="Sorry, we could not take this order"), 500
    finally:
        ORDER_SECONDS.observe(time.monotonic() - started)
    ORDERS.labels(status="ok").inc()
    log("INFO", "Order placed", order_id=order_id, item=item, qty=qty, total=total)
    return jsonify(order_id=order_id, item=item, qty=qty, total=total)
