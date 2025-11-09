-- Databricks Metric Views Demo: Dimension Tables for Joins
-- This creates dimension tables to demonstrate JOIN capability in metric views

-- If you created the demo_catalog, use it:
-- USE CATALOG demo_catalog;

USE SCHEMA metric_view_demo;

-- ============================================
-- DIMENSION TABLE 1: Products
-- ============================================
-- This enriches our product data with more attributes

DROP TABLE IF EXISTS dim_products;

CREATE TABLE dim_products (
  product_id STRING,
  product_name STRING,
  product_category STRING,
  product_subcategory STRING,
  brand STRING,
  list_price DECIMAL(10,2),
  supplier STRING,
  launch_date DATE
) USING DELTA;

INSERT INTO dim_products VALUES
-- Electronics - Computers
('P001', 'Laptop Pro', 'Electronics', 'Computers', 'TechBrand', 1299.99, 'Global Tech Supply', '2023-01-15'),
('P007', 'Keyboard Mechanical', 'Electronics', 'Accessories', 'TechBrand', 149.99, 'Global Tech Supply', '2023-03-01'),

-- Electronics - Peripherals
('P002', 'Wireless Mouse', 'Electronics', 'Accessories', 'ErgoTech', 29.99, 'Peripheral Plus', '2022-11-20'),
('P003', 'USB-C Hub', 'Electronics', 'Accessories', 'ConnectPro', 49.99, 'Peripheral Plus', '2023-02-10'),

-- Office Supplies - Furniture
('P004', 'Desk Chair', 'Office Supplies', 'Furniture', 'ComfortSeating', 199.99, 'Office Depot Inc', '2022-09-15'),
('P005', 'Standing Desk', 'Office Supplies', 'Furniture', 'ErgoWork', 599.99, 'Office Depot Inc', '2023-01-05'),
('P006', 'Monitor Arm', 'Office Supplies', 'Accessories', 'ErgoWork', 89.99, 'Office Depot Inc', '2022-10-20');

-- ============================================
-- DIMENSION TABLE 2: Customers
-- ============================================
-- This adds customer demographics and details

DROP TABLE IF EXISTS dim_customers;

CREATE TABLE dim_customers (
  customer_id STRING,
  customer_name STRING,
  customer_segment STRING,
  industry STRING,
  company_size STRING,
  account_manager STRING,
  signup_date DATE,
  lifetime_value DECIMAL(10,2)
) USING DELTA;

INSERT INTO dim_customers VALUES
-- Enterprise Customers
('C001', 'Acme Corporation', 'Enterprise', 'Technology', 'Large (1000+)', 'Sarah Johnson', '2022-01-15', 125000.00),
('C002', 'TechStart Inc', 'Enterprise', 'Technology', 'Medium (100-999)', 'Sarah Johnson', '2022-03-20', 85000.00),
('C003', 'Global Industries', 'Enterprise', 'Manufacturing', 'Large (1000+)', 'Mike Chen', '2021-11-05', 150000.00),

-- SMB Customers
('C004', 'Small Shop LLC', 'SMB', 'Retail', 'Small (1-99)', 'Lisa Martinez', '2023-02-10', 15000.00),
('C005', 'Startup Ventures', 'SMB', 'Technology', 'Small (1-99)', 'Lisa Martinez', '2023-01-08', 22000.00),
('C006', 'Boutique Services', 'SMB', 'Services', 'Small (1-99)', 'David Lee', '2022-12-15', 18000.00);

-- ============================================
-- DIMENSION TABLE 3: Regions
-- ============================================
-- This adds regional hierarchy and details

DROP TABLE IF EXISTS dim_regions;

CREATE TABLE dim_regions (
  region STRING,
  region_manager STRING,
  country STRING,
  territory STRING,
  sales_target DECIMAL(12,2)
) USING DELTA;

INSERT INTO dim_regions VALUES
('West', 'Jennifer Smith', 'USA', 'Western Territory', 500000.00),
('East', 'Robert Brown', 'USA', 'Eastern Territory', 450000.00),
('Central', 'Maria Garcia', 'USA', 'Central Territory', 400000.00);

-- ============================================
-- UPDATE: Add customer references to transactions
-- ============================================
-- We need to link our sales_transactions to customers

-- First, let's add a customer_id column to sales_transactions
ALTER TABLE sales_transactions ADD COLUMN customer_id STRING;

-- Update existing transactions with customer IDs
-- Assigning customers based on customer segment and some logic
UPDATE sales_transactions SET customer_id = 'C001' WHERE transaction_id IN ('TXN001', 'TXN004', 'TXN010');
UPDATE sales_transactions SET customer_id = 'C002' WHERE transaction_id IN ('TXN003', 'TXN006', 'TXN009', 'TXN015', 'TXN017', 'TXN019', 'TXN020');
UPDATE sales_transactions SET customer_id = 'C003' WHERE transaction_id IN ('TXN012');
UPDATE sales_transactions SET customer_id = 'C004' WHERE transaction_id IN ('TXN002', 'TXN007', 'TXN008', 'TXN011', 'TXN014', 'TXN016', 'TXN018');
UPDATE sales_transactions SET customer_id = 'C005' WHERE transaction_id IN ('TXN005', 'TXN013', 'TXN021');
UPDATE sales_transactions SET customer_id = 'C006' WHERE transaction_id IN ('TXN009');

-- Verify the dimension tables
SELECT 'Products Dimension:' AS table_name;
SELECT * FROM dim_products ORDER BY product_category, product_id;

SELECT 'Customers Dimension:' AS table_name;
SELECT * FROM dim_customers ORDER BY customer_segment, customer_id;

SELECT 'Regions Dimension:' AS table_name;
SELECT * FROM dim_regions ORDER BY region;

SELECT 'Updated Transactions (with customer_id):' AS table_name;
SELECT transaction_id, transaction_date, product_id, customer_id, region, revenue
FROM sales_transactions
ORDER BY transaction_date
LIMIT 10;

SELECT 'Setup complete! Dimension tables created.' AS status;
