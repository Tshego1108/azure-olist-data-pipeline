/* =====================================================================
   01_create_staging.sql
   Staging layer: raw copies of the Olist CSVs, loaded as-is by Azure
   Data Factory. Columns are text on purpose so messy values can never
   break the load; types are enforced later in the dbo layer.
   Run the CREATE SCHEMA statement on its own first (the Azure portal
   query editor does not support the GO separator).
   ===================================================================== */

CREATE SCHEMA staging;

CREATE TABLE staging.customers (
    customer_id NVARCHAR(50),
    customer_unique_id NVARCHAR(50),
    customer_zip_code_prefix NVARCHAR(10),
    customer_city NVARCHAR(100),
    customer_state NVARCHAR(10)
);

CREATE TABLE staging.orders (
    order_id NVARCHAR(50),
    customer_id NVARCHAR(50),
    order_status NVARCHAR(30),
    order_purchase_timestamp NVARCHAR(30),
    order_approved_at NVARCHAR(30),
    order_delivered_carrier_date NVARCHAR(30),
    order_delivered_customer_date NVARCHAR(30),
    order_estimated_delivery_date NVARCHAR(30)
);

CREATE TABLE staging.order_items (
    order_id NVARCHAR(50),
    order_item_id NVARCHAR(10),
    product_id NVARCHAR(50),
    seller_id NVARCHAR(50),
    shipping_limit_date NVARCHAR(30),
    price NVARCHAR(30),
    freight_value NVARCHAR(30)
);

CREATE TABLE staging.order_payments (
    order_id NVARCHAR(50),
    payment_sequential NVARCHAR(10),
    payment_type NVARCHAR(30),
    payment_installments NVARCHAR(10),
    payment_value NVARCHAR(30)
);

-- Note: 'lenght' is the original (misspelt) column name in the Kaggle file.
CREATE TABLE staging.products (
    product_id NVARCHAR(50),
    product_category_name NVARCHAR(100),
    product_name_lenght NVARCHAR(10),
    product_description_lenght NVARCHAR(10),
    product_photos_qty NVARCHAR(10),
    product_weight_g NVARCHAR(20),
    product_length_cm NVARCHAR(20),
    product_height_cm NVARCHAR(20),
    product_width_cm NVARCHAR(20)
);

CREATE TABLE staging.sellers (
    seller_id NVARCHAR(50),
    seller_zip_code_prefix NVARCHAR(10),
    seller_city NVARCHAR(100),
    seller_state NVARCHAR(10)
);

CREATE TABLE staging.category_translation (
    product_category_name NVARCHAR(100),
    product_category_name_english NVARCHAR(100)
);
