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
