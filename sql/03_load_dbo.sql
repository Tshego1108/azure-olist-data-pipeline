/* =====================================================================
   03_load_dbo.sql
   Staging -> dbo. This is the cleaning step:
     - NULLIF(x, '')     turns blank strings into real NULLs
     - TRY_CAST          converts text to typed values; bad values become
                         NULL instead of failing the whole load
     - UPPER(TRIM(...))  standardises city/state text
     - LEFT JOIN         translates Portuguese category names to English,
                         with a fallback so no product is left uncategorised
     - Derived columns   delivery_days and delivered_late
   Run each INSERT in this order (foreign keys need parents loaded first).
   ===================================================================== */

INSERT INTO dbo.dim_customers
SELECT customer_id, customer_unique_id,
       NULLIF(customer_zip_code_prefix, ''),
       UPPER(TRIM(customer_city)),
       UPPER(TRIM(customer_state))
FROM staging.customers;

INSERT INTO dbo.dim_sellers
SELECT seller_id,
       NULLIF(seller_zip_code_prefix, ''),
       UPPER(TRIM(seller_city)),
       UPPER(TRIM(seller_state))
FROM staging.sellers;

INSERT INTO dbo.dim_products
SELECT p.product_id,
       NULLIF(p.product_category_name, ''),
       COALESCE(t.product_category_name_english,
                NULLIF(p.product_category_name, ''),
                'unknown'),
       TRY_CAST(NULLIF(p.product_weight_g, '') AS INT),
       TRY_CAST(NULLIF(p.product_length_cm, '') AS INT),
       TRY_CAST(NULLIF(p.product_height_cm, '') AS INT),
       TRY_CAST(NULLIF(p.product_width_cm, '') AS INT),
       TRY_CAST(NULLIF(p.product_photos_qty, '') AS INT)
FROM staging.products p
LEFT JOIN staging.category_translation t
       ON t.product_category_name = p.product_category_name;

INSERT INTO dbo.fact_orders
SELECT order_id, customer_id, order_status,
       TRY_CAST(NULLIF(order_purchase_timestamp, '') AS DATETIME2),
       TRY_CAST(NULLIF(order_approved_at, '') AS DATETIME2),
       TRY_CAST(NULLIF(order_delivered_carrier_date, '') AS DATETIME2),
       TRY_CAST(NULLIF(order_delivered_customer_date, '') AS DATETIME2),
       TRY_CAST(NULLIF(order_estimated_delivery_date, '') AS DATE),
       DATEDIFF(DAY,
           TRY_CAST(NULLIF(order_purchase_timestamp, '') AS DATETIME2),
           TRY_CAST(NULLIF(order_delivered_customer_date, '') AS DATETIME2)),
       CASE WHEN TRY_CAST(NULLIF(order_delivered_customer_date, '') AS DATETIME2) IS NULL THEN NULL
            WHEN CAST(TRY_CAST(order_delivered_customer_date AS DATETIME2) AS DATE)
                 > TRY_CAST(order_estimated_delivery_date AS DATE) THEN 1
            ELSE 0 END
FROM staging.orders;

INSERT INTO dbo.fact_order_items
SELECT order_id,
       TRY_CAST(order_item_id AS INT),
       product_id, seller_id,
       TRY_CAST(price AS DECIMAL(10,2)),
       TRY_CAST(freight_value AS DECIMAL(10,2))
FROM staging.order_items;

INSERT INTO dbo.fact_payments
SELECT order_id,
       TRY_CAST(payment_sequential AS INT),
       payment_type,
       TRY_CAST(NULLIF(payment_installments, '') AS INT),
       TRY_CAST(payment_value AS DECIMAL(10,2))
FROM staging.order_payments;
