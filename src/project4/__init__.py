# test_item.py
from connect import get_connection
from psycopg2.extras import execute_values

conn = get_connection()
cur  = conn.cursor()

# Lấy product thật
cur.execute("SELECT product_id, seller_id, discount_price FROM product LIMIT 5;")
products = cur.fetchall()
print("Products:", products)

# Insert 1 order thử
cur.execute("""
    INSERT INTO orders (order_date, seller_id, status, total_amount, created_at)
    VALUES ('2025-08-01', %s, 'PLACED', 0.0, '2025-08-01')
    RETURNING order_id;
""", (int(products[0][1]),))
order_id = cur.fetchone()[0]
print("Order inserted, id:", order_id)

# Insert order_item thử
cur.execute("""
    INSERT INTO order_item (order_id, product_id, quantity, unit_price)
    VALUES (%s, %s, %s, %s)
    RETURNING order_item_id;
""", (order_id, int(products[0][0]), 2, float(products[0][2])))
print("Item inserted, id:", cur.fetchone())

conn.commit()
cur.close()
conn.close()
print("OK!")