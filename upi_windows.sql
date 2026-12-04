-- Session 13: Window Functions (Part 1: OVER, PARTITION BY)
-- Database: upi_payments_db

DROP DATABASE IF EXISTS upi_payments_db;
CREATE DATABASE upi_payments_db;
USE upi_payments_db;

-- Task 1: Create payments table and insert 24 fictional UPI-style payments
CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    sender_handle VARCHAR(60) NOT NULL,
    merchant_category VARCHAR(50) NOT NULL,
    amount_inr DECIMAL(10, 2) NOT NULL,
    paid_on DATE NOT NULL
);

-- 6 invented handles, 4 categories, amounts 20 to 4,000, October 2026 dates
-- Tie example: payment_id 2 and 14 in 'Dining' both have amount_inr = 1250.00
INSERT INTO payments (payment_id, sender_handle, merchant_category, amount_inr, paid_on) VALUES
    (1,  'asha@fictbank',  'Groceries',  420.00, '2026-10-01'),
    (2,  'rohan@fictbank', 'Dining',    1250.00, '2026-10-02'),
    (3,  'meera@novapay',  'Transport',   45.00, '2026-10-02'),
    (4,  'kabir@novapay',  'Utilities', 1850.00, '2026-10-03'),
    (5,  'diya@zenupi',    'Groceries', 1240.00, '2026-10-04'),
    (6,  'vivek@zenupi',   'Transport',  180.00, '2026-10-05'),
    (7,  'asha@fictbank',  'Utilities', 2400.00, '2026-10-06'),
    (8,  'rohan@fictbank', 'Transport',   20.00, '2026-10-07'),
    (9,  'meera@novapay',  'Groceries',  890.00, '2026-10-08'),
    (10, 'kabir@novapay',  'Dining',    1450.00, '2026-10-09'),
    (11, 'diya@zenupi',    'Utilities', 3950.00, '2026-10-10'),
    (12, 'vivek@zenupi',   'Dining',     320.00, '2026-10-11'),
    (13, 'asha@fictbank',  'Dining',     980.00, '2026-10-12'),
    (14, 'meera@novapay',  'Dining',    1250.00, '2026-10-14'),
    (15, 'rohan@fictbank', 'Groceries',  540.00, '2026-10-15'),
    (16, 'kabir@novapay',  'Transport',  260.00, '2026-10-16'),
    (17, 'diya@zenupi',    'Dining',    1120.00, '2026-10-18'),
    (18, 'vivek@zenupi',   'Utilities', 1620.00, '2026-10-19'),
    (19, 'asha@fictbank',  'Transport',   95.00, '2026-10-21'),
    (20, 'rohan@fictbank', 'Utilities', 4000.00, '2026-10-22'),
    (21, 'meera@novapay',  'Utilities', 1100.00, '2026-10-24'),
    (22, 'kabir@novapay',  'Groceries',  760.00, '2026-10-26'),
    (23, 'diya@zenupi',    'Transport',  140.00, '2026-10-28'),
    (24, 'vivek@zenupi',   'Groceries', 1580.00, '2026-10-30');

-- Task 2: Every payment with overall average and difference from average (24 rows)
SELECT
    payment_id,
    sender_handle,
    merchant_category,
    amount_inr,
    paid_on,
    ROUND(AVG(amount_inr) OVER (), 2) AS overall_avg,
    ROUND(amount_inr - AVG(amount_inr) OVER (), 2) AS diff_from_avg
FROM payments
ORDER BY payment_id;

-- Task 3: Category average, category total, and % share of category total (24 rows; no GROUP BY or subquery)
SELECT
    payment_id,
    sender_handle,
    merchant_category,
    amount_inr,
    ROUND(AVG(amount_inr) OVER (PARTITION BY merchant_category), 2) AS category_avg,
    SUM(amount_inr) OVER (PARTITION BY merchant_category) AS category_total,
    ROUND((amount_inr / SUM(amount_inr) OVER (PARTITION BY merchant_category)) * 100, 2) AS pct_of_category
FROM payments
ORDER BY merchant_category, payment_id;

-- Task 4: Running total per sender_handle ordered by paid_on, payment_id
SELECT
    sender_handle,
    paid_on,
    amount_inr,
    SUM(amount_inr) OVER (PARTITION BY sender_handle ORDER BY paid_on, payment_id) AS running_total_inr
FROM payments
ORDER BY sender_handle, paid_on, payment_id;
