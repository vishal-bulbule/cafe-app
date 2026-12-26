import main
from main import app

client = app.test_client()


def test_home_page_opens():
    assert client.get("/").status_code == 200


def test_two_chai_cost_80():
    reply = client.post("/order", json={"item": "Masala Chai", "qty": 2})
    assert reply.status_code == 200
    assert reply.get_json()["total"] == 80


def test_unknown_item_is_refused():
    assert client.post("/order", json={"item": "Pizza"}).status_code == 400


def test_email_is_logged_only_when_switched_on(monkeypatch, capsys):
    order = {"item": "Brownie", "email": "customer1@example.com"}
    monkeypatch.setattr(main, "LOG_CUSTOMER_EMAIL", True)
    client.post("/order", json=order)
    assert "customer1@example.com" in capsys.readouterr().out
    monkeypatch.setattr(main, "LOG_CUSTOMER_EMAIL", False)
    client.post("/order", json=order)
    assert "customer1@example.com" not in capsys.readouterr().out


def test_failed_payment_is_logged_as_error(monkeypatch, capsys):
    monkeypatch.setattr(main, "PAYMENTS_URL", "http://127.0.0.1:9/pay")
    assert client.post("/order", json={"item": "Brownie"}).status_code == 500
    line = capsys.readouterr().out
    assert '"severity": "ERROR"' in line and "Order failed" in line
