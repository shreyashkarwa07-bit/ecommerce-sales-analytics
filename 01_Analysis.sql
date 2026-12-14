CREATE TABLE customers (
  customer_id VARCHAR(50),
  customer_unique_id VARCHAR(50),
  customer_zip_code_prefix VARCHAR(10),
  customer_city VARCHAR(100),
  customer_state VARCHAR(5)
);

CREATE TABLE orders (
  order_id VARCHAR(50),
  customer_id VARCHAR(50),
  order_status VARCHAR(30),
  order_purchase_timestamp TIMESTAMP,
  order_approved_at TIMESTAMP,
  order_delivered_carrier_date TIMESTAMP,
  order_delivered_customer_date TIMESTAMP,
  order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
  order_id VARCHAR(50),
  order_item_id INT,
  product_id VARCHAR(50),
  seller_id VARCHAR(50),
  shipping_limit_date TIMESTAMP,
  price NUMERIC(10,2),
  freight_value NUMERIC(10,2)
);

CREATE TABLE products (
  product_id VARCHAR(50),
  product_category_name VARCHAR(100),
  product_name_lenght INT,
  product_description_lenght INT,
  product_photos_qty INT,
  product_weight_g INT,
  product_length_cm INT,
  product_height_cm INT,
  product_width_cm INT
);

CREATE TABLE category_translation (
  product_category_name VARCHAR(100),
  product_category_name_english VARCHAR(100)
);

DELETE FROM category_translation
WHERE product_category_name = 'product_category_name';

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS unique_orders
FROM orders;

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customer_id) AS unique_customers
FROM customers;

SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT (order_id, order_item_id)) AS unique_items
FROM order_items;

SELECT
  COUNT(*) AS total_orders,
  COUNT(*) FILTER (WHERE order_approved_at IS NULL) AS missing_approved,
  COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS missing_delivered
FROM orders;

SELECT COUNT(*) AS products_without_category
FROM products
WHERE product_category_name IS NULL;

SELECT COUNT(*) AS items_without_order
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

SELECT COUNT(*) AS delivered_before_purchase
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

CREATE VIEW sales_clean AS
SELECT
  o.order_id,
  c.customer_unique_id,
  c.customer_city,
  c.customer_state,
  o.order_purchase_timestamp::date AS order_date,
  DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month,
  COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
  oi.product_id,
  oi.price,
  oi.freight_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered';

SELECT COUNT(*) AS rows_in_view,
       COUNT(DISTINCT order_id) AS delivered_orders,
       ROUND(SUM(price), 2) AS total_revenue
FROM sales_clean;

SELECT order_month,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(price), 2) AS revenue
FROM sales_clean
GROUP BY order_month
ORDER BY order_month;

SELECT category,
       ROUND(SUM(price), 2) AS revenue,
       COUNT(DISTINCT order_id) AS orders
FROM sales_clean
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

WITH monthly AS (
  SELECT order_month, SUM(price) AS revenue
  FROM sales_clean
  GROUP BY order_month
)
SELECT order_month,
       ROUND(revenue, 2) AS revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY order_month))
             / LAG(revenue) OVER (ORDER BY order_month) * 100, 1) AS growth_pct
FROM monthly
ORDER BY order_month;




























