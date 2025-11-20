
DROP SCHEMA IF EXISTS g1 CASCADE;
CREATE SCHEMA g1;
SET search_path TO g1;

CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          product_name VARCHAR(100),
                          stock INT CHECK (stock >= 0),
                          price NUMERIC(10,2)
);

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_name VARCHAR(100),
                        total_amount NUMERIC(10,2) DEFAULT 0,
                        created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE order_items (
                             order_item_id SERIAL PRIMARY KEY,
                             order_id INT REFERENCES orders(order_id),
                             product_id INT REFERENCES products(product_id),
                             quantity INT,
                             subtotal NUMERIC(10,2)
);

INSERT INTO products (product_name, stock, price) VALUES
                                                      ('Laptop', 10, 1000.00),
                                                      ('Mouse', 10, 50.00);

BEGIN;

INSERT INTO orders (customer_name) VALUES ('Nguyen Van A');

UPDATE products SET stock = stock - 2 WHERE product_id = 1;
INSERT INTO order_items (order_id, product_id, quantity, subtotal)
VALUES (currval('orders_order_id_seq'), 1, 2, 2 * 1000.00);

UPDATE products SET stock = stock - 1 WHERE product_id = 2;
INSERT INTO order_items (order_id, product_id, quantity, subtotal)
VALUES (currval('orders_order_id_seq'), 2, 1, 1 * 50.00);

UPDATE orders
SET total_amount = (SELECT SUM(subtotal) FROM order_items WHERE order_id = currval('orders_order_id_seq'))
WHERE order_id = currval('orders_order_id_seq');

COMMIT;

SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;

UPDATE products SET stock = 0 WHERE product_id = 2;

BEGIN;

INSERT INTO orders (customer_name) VALUES ('Tran Van B');

UPDATE products SET stock = stock - 2 WHERE product_id = 1;
INSERT INTO order_items (order_id, product_id, quantity, subtotal)
VALUES (currval('orders_order_id_seq'), 1, 2, 2 * 1000.00);

UPDATE products SET stock = stock - 1 WHERE product_id = 2;

ROLLBACK;

SELECT * FROM products;
SELECT * FROM orders;