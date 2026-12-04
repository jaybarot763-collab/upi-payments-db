-- Session 14: Window Functions (Part 2: ROW_NUMBER, RANK, DENSE_RANK)
-- Database: upi_payments_db

USE upi_payments_db;

-- Task 1: Number each sender_handle's payments from newest to oldest using ROW_NUMBER
SELECT
    payment_id,
    sender_handle,
    merchant_category,
    amount_inr,
    paid_on,
    ROW_NUMBER() OVER (
        PARTITION BY sender_handle
        ORDER BY paid_on DESC, payment_id DESC
    ) AS payment_no
FROM payments
ORDER BY sender_handle, payment_no;

-- Task 2: Rank payments by amount_inr within each merchant_category (RANK vs DENSE_RANK)
SELECT
    payment_id,
    sender_handle,
    merchant_category,
    amount_inr,
    RANK() OVER (
        PARTITION BY merchant_category
        ORDER BY amount_inr DESC
    ) AS amount_rank,
    DENSE_RANK() OVER (
        PARTITION BY merchant_category
        ORDER BY amount_inr DESC
    ) AS amount_dense_rank
FROM payments
ORDER BY merchant_category, amount_dense_rank, payment_id;

-- Task 3: Latest payment for each sender_handle using CTE + ROW_NUMBER (expected: 6 rows)
WITH ranked_payments AS (
    SELECT
        sender_handle,
        paid_on,
        amount_inr,
        ROW_NUMBER() OVER (
            PARTITION BY sender_handle
            ORDER BY paid_on DESC, payment_id DESC
        ) AS rn
    FROM payments
)
SELECT sender_handle, paid_on, amount_inr
FROM ranked_payments
WHERE rn = 1
ORDER BY sender_handle;

-- Task 4: Top 2 largest amount_inr values per merchant_category using DENSE_RANK in a CTE (keeping ties)
WITH category_ranks AS (
    SELECT
        payment_id,
        sender_handle,
        merchant_category,
        amount_inr,
        paid_on,
        DENSE_RANK() OVER (
            PARTITION BY merchant_category
            ORDER BY amount_inr DESC
        ) AS dr
    FROM payments
)
SELECT
    merchant_category,
    payment_id,
    sender_handle,
    amount_inr,
    dr AS category_rank
FROM category_ranks
WHERE dr <= 2
ORDER BY merchant_category, dr, payment_id;
