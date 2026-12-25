"""The payments service. It says yes to everything. From episode 9."""
from flask import Flask, jsonify, request

app = Flask(__name__)


@app.get("/healthz")
def healthz():
    return "ok"


@app.post("/pay")
def pay():
    return jsonify(paid=True, order_id=request.get_json()["order_id"])
