/* =====================================================================
   02_create_dbo_tables.sql
   Clean layer: a small star schema with proper data types, primary keys
   and foreign keys. Dimensions first, then facts (FK dependency order).
   ===================================================================== */

-- Dimensions -----------------------------------------------------------
CREATE TABLE dbo.dim_customers (
    customer_id        NVARCHAR(50) NOT NULL PRIMARY KEY,
    customer_unique_id NVARCHAR(50) NOT NULL,
    zip_code_prefix    NVARCHAR(10),
    city               NVARCHAR(100),
    state              CHAR(2)
);

CREATE TABLE dbo.dim_products (
    product_id   NVARCHAR(50) NOT NULL PRIMARY KEY,
    category_pt  NVARCHAR(100),
    category_en  NVARCHAR(100) NOT NULL,
    weight_g     INT,
    length_cm    INT,
    height_cm    INT,
    width_cm     INT,
    photos_qty   INT
);

CREATE TABLE dbo.dim_sellers (
    seller_id       NVARCHAR(50) NOT NULL PRIMARY KEY,
    zip_code_prefix NVARCHAR(10),
    city            NVARCHAR(100),
    state           CHAR(2)
);

-- Facts ----------------------------------------------------------------
CREATE TABLE dbo.fact_orders (
    order_id                 NVARCHAR(50) NOT NULL PRIMARY KEY,
    customer_id              NVARCHAR(50) NOT NULL
        REFERENCES dbo.dim_customers(customer_id),
    order_status             NVARCHAR(30) NOT NULL,
    purchase_ts              DATETIME2,
    approved_ts              DATETIME2,
    delivered_carrier_ts     DATETIME2,
    delivered_customer_ts    DATETIME2,
    estimated_delivery_date  DATE,
    delivery_days            INT,
    delivered_late           BIT
);

CREATE TABLE dbo.fact_order_items (
    order_id      NVARCHAR(50) NOT NULL REFERENCES dbo.fact_orders(order_id),
    order_item_id INT NOT NULL,
    product_id    NVARCHAR(50) NOT NULL REFERENCES dbo.dim_products(product_id),
    seller_id     NVARCHAR(50) NOT NULL REFERENCES dbo.dim_sellers(seller_id),
    price         DECIMAL(10,2) NOT NULL,
    freight_value DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE dbo.fact_payments (
    order_id             NVARCHAR(50) NOT NULL REFERENCES dbo.fact_orders(order_id),
    payment_sequential   INT NOT NULL,
    payment_type         NVARCHAR(30) NOT NULL,
    payment_installments INT,
    payment_value        DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential)
);
