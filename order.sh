#!/usr/bin/env bash
# Orders one chai and shows how long it took. CAFE_URL is the café's address, like http://203.0.113.10
curl -s -o /dev/null -w 'order took %{time_total} s\n' -X POST -H 'Content-Type: application/json' \
  -d '{"item":"Masala Chai","qty":1}' "$CAFE_URL/order"
