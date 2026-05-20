
import random
import numpy as np
import pandas as pd
from psycopg2.extras import execute_values
from connect import get_connection


# ── Config ────────────────────────────────────────────────────
TOTAL_ORDERS = 2_868_686
BATCH_SIZE = 50_000

STATUS_CHOICES = ["PLACED", "PAID", "DELIVERED", "SHIPPED", "CANCELLED", "RETURNED"]
STATUS_WEIGHTS = [0.05, 0.04, 0.70, 0.11, 0.07, 0.03]


def run():
    conn = get_connection()

    try:
        # ── 1. Load products ──────────────────────────────────
        with conn.cursor() as cur:
            cur.execute("""
                SELECT product_id, seller_id, discount_price
                FROM product
                WHERE discount_price IS NOT NULL;
            """)
            rows = cur.fetchall()

        df_products = pd.DataFrame(
            rows,
            columns=["product_id", "seller_id", "discount_price"]
        )

        if df_products.empty:
            raise Exception("Bảng product không có dữ liệu hợp lệ.")

        sellers = df_products["seller_id"].unique()

        print(
            f"Products: {len(df_products):,} | "
            f"Sellers: {len(sellers):,} | "
            f"Orders: {TOTAL_ORDERS:,}"
        )

        # ── 2. Tạo lookup seller → products ────────────────────
        seller_lookup = {
            int(sid): list(
                zip(
                    grp["product_id"].astype(int),
                    grp["discount_price"].astype(float)
                )
            )
            for sid, grp in df_products.groupby("seller_id")
            if len(grp) >= 4
        }

        inserted = 0

        # ── 3. Insert theo batch ───────────────────────────────
        while inserted < TOTAL_ORDERS:
            n = min(BATCH_SIZE, TOTAL_ORDERS - inserted)

            sids = [int(s) for s in np.random.choice(sellers, size=n)]

            order_dates = pd.to_datetime(
                np.random.randint(
                    pd.Timestamp("2025-08-01").value,
                    pd.Timestamp("2025-10-31").value,
                    size=n,
                )
            ).date.tolist()

            statuses = random.choices(
                STATUS_CHOICES,
                weights=STATUS_WEIGHTS,
                k=n
            )

            with conn.cursor() as cur:
                # ── 3.1 Insert orders và lấy đủ order_id ──────
                order_ids_result = execute_values(
                    cur,
                    """
                    INSERT INTO orders
                        (order_date, seller_id, status, total_amount, created_at)
                    VALUES %s
                    RETURNING order_id;
                    """,
                    [
                        (
                            order_dates[i],
                            sids[i],
                            statuses[i],
                            0.0,
                            order_dates[i]
                        )
                        for i in range(n)
                    ],
                    fetch=True
                )

                order_ids = [row[0] for row in order_ids_result]

                if len(order_ids) != n:
                    raise Exception(
                        f"Lỗi RETURNING order_id: expected {n}, got {len(order_ids)}"
                    )

                # ── 3.2 Generate order_items ──────────────────
                item_rows = []
                order_totals = []

                for oid, sid in zip(order_ids, sids):
                    products = seller_lookup[sid]

                    n_items = random.randint(3, 4)
                    selected = random.sample(products, n_items)

                    total = 0.0

                    for pid, price in selected:
                        qty = random.randint(1, 5)
                        unit_price = round(float(price), 2)

                        total += qty * unit_price

                        item_rows.append(
                            (
                                int(oid),
                                int(pid),
                                int(qty),
                                unit_price
                            )
                        )

                    order_totals.append(
                        (
                            int(oid),
                            round(total, 2)
                        )
                    )

                # ── 3.3 Insert order_items ────────────────────
                execute_values(
                    cur,
                    """
                    INSERT INTO order_item
                        (order_id, product_id, quantity, unit_price)
                    VALUES %s;
                    """,
                    item_rows
                )

                # ── 3.4 Update total_amount ───────────────────
                execute_values(
                    cur,
                    """
                    UPDATE orders
                    SET total_amount = data.total
                    FROM (VALUES %s) AS data(order_id, total)
                    WHERE orders.order_id = data.order_id;
                    """,
                    order_totals
                )

            conn.commit()
            inserted += n

            print(
                f"{inserted:>10,} / {TOTAL_ORDERS:,} orders inserted | "
                f"items batch: {len(item_rows):,}"
            )

    except Exception as e:
        conn.rollback()
        print("Lỗi — đã rollback:")
        print(e)

    finally:
        conn.close()
        print("Đã đóng connection.")


if __name__ == "__main__":
    run()