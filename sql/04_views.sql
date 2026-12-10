/* =====================================================================
   04_views.sql
   Reporting views consumed by Power BI. Business logic lives in SQL so
   the dashboard stays thin. Sales views count DELIVERED orders only.
   Run each CREATE VIEW as its own batch (a view must be the only
   statement in a batch).
   ===================================================================== */

-- Monthly sales --------------------------------------------------------
CREATE VIEW dbo.vw_monthly_sales AS
SELECT
    DATEFROMPARTS(YEAR(o.purchase_ts), MONTH(o.purchase_ts), 1) AS month_start,
    COUNT(DISTINCT o.order_id)                                  AS orders,
    SUM(i.price)                                                AS revenue,
    SUM(i.freight_value)                                        AS freight,
    SUM(i.price) / COUNT(DISTINCT o.order_id)                   AS avg_order_value
FROM dbo.fact_orders o
JOIN dbo.fact_order_items i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.purchase_ts IS NOT NULL
GROUP BY DATEFROMPARTS(YEAR(o.purchase_ts), MONTH(o.purchase_ts), 1);

-- Category performance -------------------------------------------------
CREATE VIEW dbo.vw_category_performance AS
SELECT p.category_en,
       COUNT(*)                                 AS items_sold,
       SUM(i.price)                             AS revenue,
       AVG(i.price)                             AS avg_price,
       RANK() OVER (ORDER BY SUM(i.price) DESC) AS revenue_rank
FROM dbo.fact_order_items i
JOIN dbo.dim_products p ON p.product_id = i.product_id
JOIN dbo.fact_orders o  ON o.order_id   = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.category_en;

-- Delivery performance by customer state -------------------------------
CREATE VIEW dbo.vw_delivery_by_state AS
SELECT c.state,
       COUNT(*)                                          AS delivered_orders,
       AVG(CAST(o.delivery_days AS DECIMAL(6,2)))        AS avg_delivery_days,
       CAST(100.0 * SUM(CAST(o.delivered_late AS INT)) / COUNT(*)
            AS DECIMAL(5,2))                             AS late_pct
FROM dbo.fact_orders o
JOIN dbo.dim_customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.delivery_days IS NOT NULL
GROUP BY c.state;

-- Seller performance ---------------------------------------------------
CREATE VIEW dbo.vw_seller_performance AS
SELECT s.seller_id,
       s.state,
       COUNT(DISTINCT i.order_id)               AS orders,
       SUM(i.price)                             AS revenue,
       RANK() OVER (ORDER BY SUM(i.price) DESC) AS revenue_rank
FROM dbo.fact_order_items i
JOIN dbo.dim_sellers s ON s.seller_id = i.seller_id
JOIN dbo.fact_orders o ON o.order_id  = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.state;

-- Payment mix (counts PAYMENTS, not orders: an order can have several) --
CREATE VIEW dbo.vw_payment_mix AS
SELECT payment_type,
       COUNT(*)                        AS payments,
       SUM(payment_value)              AS total_value,
       AVG(payment_installments * 1.0) AS avg_installments
FROM dbo.fact_payments
GROUP BY payment_type;
