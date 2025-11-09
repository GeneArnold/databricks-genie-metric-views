-- Databricks Metric Views Demo: Create Sample Sales Data
-- This script creates a sample sales transactions table for learning metric views

-- Step 1: Create a catalog and schema for our demo (if needed)
-- You may need to adjust this based on your workspace permissions
-- CREATE CATALOG IF NOT EXISTS demo_catalog;
-- USE CATALOG demo_catalog;

-- For this demo, we'll use the default catalog and create a schema
CREATE SCHEMA IF NOT EXISTS metric_view_demo;
USE SCHEMA metric_view_demo;

-- Step 2: Create a sales transactions table
DROP TABLE IF EXISTS sales_transactions;

CREATE TABLE sales_transactions (
  transaction_id STRING,
  transaction_date DATE,
  transaction_timestamp TIMESTAMP,
  product_id STRING,
  product_name STRING,
  product_category STRING,
  region STRING,
  customer_segment STRING,
  quantity INT,
  unit_price DECIMAL(10,2),
  revenue DECIMAL(10,2),
  cost DECIMAL(10,2)
) USING DELTA;

-- Step 3: Insert sample data
INSERT INTO sales_transactions VALUES
-- Electronics - January 2024
('TXN001', '2024-01-05', '2024-01-05 10:30:00', 'P001', 'Laptop Pro', 'Electronics', 'West', 'Enterprise', 2, 1299.99, 2599.98, 1800.00),
('TXN002', '2024-01-08', '2024-01-08 14:20:00', 'P002', 'Wireless Mouse', 'Electronics', 'East', 'SMB', 5, 29.99, 149.95, 75.00),
('TXN003', '2024-01-12', '2024-01-12 09:15:00', 'P003', 'USB-C Hub', 'Electronics', 'West', 'Enterprise', 3, 49.99, 149.97, 90.00),
('TXN004', '2024-01-15', '2024-01-15 16:45:00', 'P001', 'Laptop Pro', 'Electronics', 'Central', 'Enterprise', 1, 1299.99, 1299.99, 900.00),

-- Office Supplies - January 2024
('TXN005', '2024-01-10', '2024-01-10 11:00:00', 'P004', 'Desk Chair', 'Office Supplies', 'East', 'SMB', 4, 199.99, 799.96, 480.00),
('TXN006', '2024-01-18', '2024-01-18 13:30:00', 'P005', 'Standing Desk', 'Office Supplies', 'West', 'Enterprise', 2, 599.99, 1199.98, 800.00),
('TXN007', '2024-01-20', '2024-01-20 10:00:00', 'P006', 'Monitor Arm', 'Office Supplies', 'Central', 'SMB', 3, 89.99, 269.97, 150.00),

-- Electronics - February 2024
('TXN008', '2024-02-03', '2024-02-03 15:20:00', 'P002', 'Wireless Mouse', 'Electronics', 'West', 'SMB', 10, 29.99, 299.90, 150.00),
('TXN009', '2024-02-07', '2024-02-07 09:45:00', 'P007', 'Keyboard Mechanical', 'Electronics', 'East', 'Enterprise', 5, 149.99, 749.95, 450.00),
('TXN010', '2024-02-12', '2024-02-12 14:10:00', 'P001', 'Laptop Pro', 'Electronics', 'West', 'Enterprise', 3, 1299.99, 3899.97, 2700.00),
('TXN011', '2024-02-15', '2024-02-15 11:30:00', 'P003', 'USB-C Hub', 'Electronics', 'Central', 'SMB', 8, 49.99, 399.92, 240.00),

-- Office Supplies - February 2024
('TXN012', '2024-02-08', '2024-02-08 10:20:00', 'P004', 'Desk Chair', 'Office Supplies', 'East', 'Enterprise', 6, 199.99, 1199.94, 720.00),
('TXN013', '2024-02-14', '2024-02-14 16:00:00', 'P005', 'Standing Desk', 'Office Supplies', 'West', 'Enterprise', 1, 599.99, 599.99, 400.00),
('TXN014', '2024-02-20', '2024-02-20 12:45:00', 'P006', 'Monitor Arm', 'Office Supplies', 'Central', 'SMB', 5, 89.99, 449.95, 250.00),

-- Electronics - March 2024
('TXN015', '2024-03-05', '2024-03-05 09:30:00', 'P001', 'Laptop Pro', 'Electronics', 'East', 'Enterprise', 4, 1299.99, 5199.96, 3600.00),
('TXN016', '2024-03-10', '2024-03-10 14:15:00', 'P002', 'Wireless Mouse', 'Electronics', 'West', 'SMB', 15, 29.99, 449.85, 225.00),
('TXN017', '2024-03-15', '2024-03-15 11:20:00', 'P007', 'Keyboard Mechanical', 'Electronics', 'Central', 'Enterprise', 3, 149.99, 449.97, 270.00),
('TXN018', '2024-03-20', '2024-03-20 15:40:00', 'P003', 'USB-C Hub', 'Electronics', 'East', 'SMB', 6, 49.99, 299.94, 180.00),

-- Office Supplies - March 2024
('TXN019', '2024-03-08', '2024-03-08 10:10:00', 'P004', 'Desk Chair', 'Office Supplies', 'West', 'Enterprise', 5, 199.99, 999.95, 600.00),
('TXN020', '2024-03-18', '2024-03-18 13:50:00', 'P005', 'Standing Desk', 'Office Supplies', 'Central', 'Enterprise', 3, 599.99, 1799.97, 1200.00),
('TXN021', '2024-03-25', '2024-03-25 16:30:00', 'P006', 'Monitor Arm', 'Office Supplies', 'East', 'SMB', 4, 89.99, 359.96, 200.00);

-- Verify the data was inserted
SELECT COUNT(*) as total_transactions FROM sales_transactions;
SELECT * FROM sales_transactions ORDER BY transaction_date LIMIT 5;
