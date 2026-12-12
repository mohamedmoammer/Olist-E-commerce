/* =============================================================================
   setup_olistmart.sql
   -----------------------------------------------------------------------------
   Creates the OlistMart database, the eight tables that "Olist E-commerce.sql"
   queries, and loads them from the Olist CSVs.

   Run this ONCE, before "Olist E-commerce.sql".

   Dialect: Microsoft SQL Server 2017 or later (BULK INSERT ... FORMAT = 'CSV'
   needs 2017+). In SSMS, open this file and press Execute.

   Before you run it
   -----------------
   1. Download the Olist Brazilian e-commerce dataset:
      https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
   2. Put the CSVs in one folder on the machine that runs SQL Server (not on
      your laptop if the server is elsewhere - BULK INSERT reads the file from
      the server's own file system, using the SQL Server service account).
   3. Set @data_folder below to that folder. Keep the trailing backslash.
   4. The file names this repo expects are listed in data/README.md. If you kept
      Kaggle's original names (olist_orders_dataset.csv and so on), either rename
      them as data/README.md describes or change the file names in the BULK
      INSERT calls below.

   If BULK INSERT is blocked on your instance (common on hosted/shared servers),
   use SSMS's "Import Flat File" wizard on each CSV with the column names and
   types from the CREATE TABLE statements below, then run the row-count check at
   the bottom of this file.
   ============================================================================= */

SET NOCOUNT ON;
GO

IF DB_ID('OlistMart') IS NULL
    CREATE DATABASE OlistMart;
GO

USE OlistMart;
GO

/* ---------------------------------------------------------------------------
   Tables
   --------------------------------------------------------------------------- */

DROP TABLE IF EXISTS dbo.Orders;
CREATE TABLE dbo.Orders (
    order_id                       VARCHAR(32)  NOT NULL,
    customer_id                    VARCHAR(32)  NOT NULL,
    order_status                   VARCHAR(20)  NOT NULL,
    order_purchase_timestamp       DATETIME2(0) NOT NULL,
    order_approved_at              DATETIME2(0) NULL,
    order_delivered_carrier_date   DATETIME2(0) NULL,
    order_delivered_customer_date  DATETIME2(0) NULL,
    order_estimated_delivery_date  DATETIME2(0) NULL
);

DROP TABLE IF EXISTS dbo.Order_Items;
CREATE TABLE dbo.Order_Items (
    order_id           VARCHAR(32)  NOT NULL,
    order_item_id      INT          NOT NULL,
    product_id         VARCHAR(32)  NOT NULL,
    seller_id          VARCHAR(32)  NOT NULL,
    shipping_limit_date DATETIME2(0) NOT NULL,
    price              DECIMAL(10,2) NOT NULL,
    freight_value      DECIMAL(10,2) NOT NULL
);

DROP TABLE IF EXISTS dbo.Customers;
CREATE TABLE dbo.Customers (
    customer_id              VARCHAR(32) NOT NULL,
    customer_unique_id       VARCHAR(32) NOT NULL,
    customer_zip_code_prefix INT         NOT NULL,
    customer_city            VARCHAR(64) NOT NULL,
    customer_state           CHAR(2)     NOT NULL
);

DROP TABLE IF EXISTS dbo.Order_Payments;
CREATE TABLE dbo.Order_Payments (
    order_id             VARCHAR(32)   NOT NULL,
    payment_sequential   INT           NOT NULL,
    payment_type         VARCHAR(20)   NOT NULL,
    payment_installments INT           NOT NULL,
    payment_value        DECIMAL(10,2) NOT NULL
);

DROP TABLE IF EXISTS dbo.Order_Reviews;
CREATE TABLE dbo.Order_Reviews (
    review_id              VARCHAR(32)   NOT NULL,
    order_id               VARCHAR(32)   NOT NULL,
    review_score           INT           NOT NULL,
    review_comment_title   VARCHAR(255)  NULL,
    review_comment_message VARCHAR(MAX)  NULL,
    review_creation_date   DATETIME2(0)  NOT NULL,
    review_answer_timestamp DATETIME2(0) NOT NULL
);

DROP TABLE IF EXISTS dbo.Products;
CREATE TABLE dbo.Products (
    product_id                 VARCHAR(32) NOT NULL,
    product_category_name      VARCHAR(64) NULL,
    product_name_lenght        INT         NULL,   -- spelling as published by Olist
    product_description_lenght INT         NULL,
    product_photos_qty         INT         NULL,
    product_weight_g           INT         NULL,
    product_length_cm          INT         NULL,
    product_height_cm          INT         NULL,
    product_width_cm           INT         NULL
);

DROP TABLE IF EXISTS dbo.Sellers;
CREATE TABLE dbo.Sellers (
    seller_id              VARCHAR(32) NOT NULL,
    seller_zip_code_prefix INT         NOT NULL,
    seller_city            VARCHAR(64) NOT NULL,
    seller_state           CHAR(2)     NOT NULL
);

DROP TABLE IF EXISTS dbo.Product_Category_Name_Translation;
CREATE TABLE dbo.Product_Category_Name_Translation (
    product_category_name         VARCHAR(64) NOT NULL,
    product_category_name_english VARCHAR(64) NOT NULL
);
GO

/* ---------------------------------------------------------------------------
   Load the CSVs
   The files are UTF-8, every field is quoted, and the review comments contain
   embedded newlines - hence FORMAT = 'CSV' (handles quoting) and
   ROWTERMINATOR = '0x0a' (the files use LF, not CRLF).
   --------------------------------------------------------------------------- */

DECLARE @data_folder NVARCHAR(4000) = N'C:\olist\data\';   -- <-- EDIT THIS

DECLARE @sql NVARCHAR(MAX);

SET @sql = N'
BULK INSERT dbo.Orders
FROM ''' + @data_folder + N'Orders.csv''
WITH (FORMAT = ''CSV'', FIRSTROW = 2, ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'');';
EXEC sys.sp_executesql @sql;

SET @sql = N'
BULK INSERT dbo.Order_Items
FROM ''' + @data_folder + N'Order_Items.csv''
WITH (FORMAT = ''CSV'', FIRSTROW = 2, ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'');';
EXEC sys.sp_executesql @sql;

SET @sql = N'
BULK INSERT dbo.Customers
FROM ''' + @data_folder + N'Customers.csv''
WITH (FORMAT = ''CSV'', FIRSTROW = 2, ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'');';
EXEC sys.sp_executesql @sql;

SET @sql = N'
BULK INSERT dbo.Order_Payments
FROM ''' + @data_folder + N'Order_Payments.csv''
WITH (FORMAT = ''CSV'', FIRSTROW = 2, ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'');';
EXEC sys.sp_executesql @sql;

SET @sql = N'
BULK INSERT dbo.Order_Reviews
FROM ''' + @data_folder + N'Order_Reviews.csv''
WITH (FORMAT = ''CSV'', FIRSTROW = 2, ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'');';
EXEC sys.sp_executesql @sql;

SET @sql = N'
BULK INSERT dbo.Products
FROM ''' + @data_folder + N'Products.csv''
WITH (FORMAT = ''CSV'', FIRSTROW = 2, ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'');';
EXEC sys.sp_executesql @sql;

SET @sql = N'
BULK INSERT dbo.Sellers
FROM ''' + @data_folder + N'Sellers.csv''
WITH (FORMAT = ''CSV'', FIRSTROW = 2, ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'');';
EXEC sys.sp_executesql @sql;

SET @sql = N'
BULK INSERT dbo.Product_Category_Name_Translation
FROM ''' + @data_folder + N'Product_Category_Name_Translation.csv''
WITH (FORMAT = ''CSV'', FIRSTROW = 2, ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'');';
EXEC sys.sp_executesql @sql;
GO

/* ---------------------------------------------------------------------------
   Check the load. These are the row counts of the published dataset; if a
   number is short, a BULK INSERT dropped rows (usually quoting or the row
   terminator).
   --------------------------------------------------------------------------- */

SELECT 'Orders'                           AS table_name, COUNT(*) AS rows_loaded, 99441 AS expected FROM dbo.Orders
UNION ALL SELECT 'Order_Items',                            COUNT(*), 112650 FROM dbo.Order_Items
UNION ALL SELECT 'Customers',                              COUNT(*),  99441 FROM dbo.Customers
UNION ALL SELECT 'Order_Payments',                         COUNT(*), 103886 FROM dbo.Order_Payments
UNION ALL SELECT 'Order_Reviews',                          COUNT(*),  99224 FROM dbo.Order_Reviews
UNION ALL SELECT 'Products',                               COUNT(*),  32951 FROM dbo.Products
UNION ALL SELECT 'Sellers',                                COUNT(*),   3095 FROM dbo.Sellers
UNION ALL SELECT 'Product_Category_Name_Translation',      COUNT(*),     71 FROM dbo.Product_Category_Name_Translation;
GO
