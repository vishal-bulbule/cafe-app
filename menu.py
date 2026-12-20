"""What we sell, and what it costs."""

MENU = ["Masala Chai", "Cappuccino", "Veg Sandwich", "Brownie"]

PRICES = {
    "Masala Chai": 40,
    "Cappuccino": 160,
    "Veg Sandwich": 120,
    "Brownie": 90,
}


def order_total(item, qty):
    return PRICES[item] * qty
