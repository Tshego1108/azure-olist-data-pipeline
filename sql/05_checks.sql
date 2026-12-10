/* =====================================================================
   05_checks.sql
   Row-count reconciliation and example analysis queries.
   ===================================================================== */

-- Staging row counts ---------------------------------------------------
SELECT 'customers' AS tbl, COUNT(*) AS rows FROM staging.customers
UNION ALL SELECT 'orders', COUNT(*) FROM staging.orders
UNION ALL SELECT 'order_items', COUNT(*) FROM staging.order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM staging.order_payments
UNION ALL SELECT 'products', COUNT(*) FROM staging.products
UNION ALL SELECT 'sellers', COUNT(*) FROM staging.sellers
UNION ALL SELECT 'category_translation', COUNT(*) FROM staging.category_translation;

-- Clean-layer row counts (should match staging for the same entities) --
SELECT 'dim_customers' AS tbl, COUNT(*) AS rows FROM dbo.dim_customers
UNION ALL SELECT 'dim_products', COUNT(*) FROM dbo.dim_products
UNION ALL SELECT 'dim_sellers', COUNT(*) FROM dbo.dim_sellers
UNION ALL SELECT 'fact_orders', COUNT(*) FROM dbo.fact_orders
UNION ALL SELECT 'fact_order_items', COUNT(*) FROM dbo.fact_order_items
UNION ALL SELECT 'fact_payments', COUNT(*) FROM dbo.fact_payments;

-- Month-on-month revenue growth (window function: LAG) ------------------
SELECT month_start,
       revenue,
       LAG(revenue) OVER (ORDER BY month_start) AS prev_month_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month_start))
             / NULLIF(LAG(revenue) OVER (ORDER BY month_start), 0), 1) AS mom_growth_pct
FROM dbo.vw_monthly_sales
ORDER BY month_start;

-- Spot checks on the views ---------------------------------------------
SELECT TOP 10 * FROM dbo.vw_category_performance ORDER BY revenue_rank;
SELECT TOP 10 * FROM dbo.vw_delivery_by_state ORDER BY late_pct DESC;
SELECT TOP 10 * FROM dbo.vw_seller_performance ORDER BY revenue_rank;
SELECT * FROM dbo.vw_payment_mix ORDER BY total_value DESC;
