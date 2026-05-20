CREATE TABLE orders (
    order_id       SERIAL PRIMARY KEY,
    order_date     TIMESTAMP,
    seller_id      INT REFERENCES seller(seller_id),
    status         VARCHAR(20) CHECK (status IN ('PLACED', 'PAID' , 'SHIPPED' , 'DELIVERED', 'CANCELLED', 'RETURNED')),
    total_amount   DECIMAL(12,2),
    created_at     TIMESTAMP
);

CREATE TABLE order_item (
    order_item_id       BIGSERIAL PRIMARY KEY,
    order_id            INT REFERENCES orders(order_id),
    product_id          INT REFERENCES product(product_id),
    quantity            INT,
    unit_price          NUMERIC(10,2),
    subtotal            NUMERIC(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    order_date          TIMESTAMP
)