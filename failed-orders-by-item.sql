SELECT jsonPayload.item AS item, COUNT(*) AS failed_orders
FROM cafe_logs.stdout
GROUP BY item
ORDER BY failed_orders DESC
