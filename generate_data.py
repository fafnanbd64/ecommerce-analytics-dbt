import random
import pandas as pd
from faker import Faker
from datetime import datetime, timedelta

fake = Faker()
random.seed(42)

PRODUCTS = [
    {"id": "P001", "name": "Acoustic Guitar",   "price": 299.99, "category": "guitars"},
    {"id": "P002", "name": "Electric Guitar",   "price": 549.99, "category": "guitars"},
    {"id": "P003", "name": "Bass Guitar",       "price": 399.99, "category": "guitars"},
    {"id": "P004", "name": "Drum Kit",          "price": 799.99, "category": "drums"},
    {"id": "P005", "name": "Keyboard 61-key",   "price": 449.99, "category": "keys"},
    {"id": "P006", "name": "Studio Headphones", "price": 149.99, "category": "audio"},
    {"id": "P007", "name": "Guitar Amplifier",  "price": 349.99, "category": "amps"},
    {"id": "P008", "name": "Microphone",        "price": 199.99, "category": "audio"},
]

EVENT_WEIGHTS = {
    "page_view":      0.50,
    "product_view":   0.25,
    "add_to_cart":    0.12,
    "checkout_start": 0.07,
    "purchase":       0.06,
}

rows = []
start = datetime.now() - timedelta(days=90)
for _ in range(10000):
    product = random.choice(PRODUCTS)
    event   = random.choices(
        list(EVENT_WEIGHTS.keys()),
        weights=list(EVENT_WEIGHTS.values())
    )[0]
    ts = start + timedelta(seconds=random.randint(0, 90 * 24 * 3600))
    rows.append({
        "event_id":    fake.uuid4(),
        "session_id":  f"S{random.randint(1, 3000):06d}",
        "user_id":     f"U{random.randint(1, 800):04d}",
        "event_type":  event,
        "product_id":  product["id"],
        "product_name":product["name"],
        "category":    product["category"],
        "price":       product["price"],
        "page_url":    f"/{product['category']}/{product['id'].lower()}",
        "occurred_at": ts.strftime("%Y-%m-%d %H:%M:%S"),
    })

pd.DataFrame(rows).to_csv("raw_events.csv", index=False)
print("Generated raw_events.csv with 10,000 rows!")