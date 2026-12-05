# Merchant Analysis

-- 1. Which merchants generate the highest transaction value?
-- Analysis:
-- Transaction count, total transaction value and average transaction value.
-- Note: Only successful merchant transactions are considered.

SELECT
    m.merchant_id,
    m.merchant_name,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 2) AS total_transaction_value,
    ROUND(AVG(t.amount), 2) AS average_transaction_value
FROM merchants AS m
INNER JOIN transactions AS t
    ON m.merchant_id = t.receiver_id
WHERE t.status = 'Success'
  AND t.receiver_type = 'Merchant'
GROUP BY
    m.merchant_id,
    m.merchant_name
ORDER BY total_transaction_value DESC;


-- 2. Which merchant categories generate the highest transaction value?
-- Analysis:
-- Business objective: Identify which types of businesses receive the most UPI payment activity.
--
-- Metrics:
-- 1. Merchant category
-- 2. Number of unique merchants
-- 3. Total transactions
-- 4. Total transaction value
-- 5. Average transaction value
-- Note: Only successful merchant transactions are considered.

SELECT
    m.merchant_category,
    COUNT(DISTINCT m.merchant_id) AS total_unique_merchants,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 2) AS total_transaction_value,
    ROUND(AVG(t.amount), 2) AS average_transaction_value
FROM merchants AS m
INNER JOIN transactions AS t
    ON m.merchant_id = t.receiver_id
WHERE t.status = 'Success'
  AND t.receiver_type = 'Merchant'
GROUP BY m.merchant_category
ORDER BY total_transaction_value DESC;


-- 3. Which merchants have the highest transaction frequency?
-- Analysis:
-- Business objective: Identify the merchants that receive the highest number of successful UPI payments.
--
-- Metrics:
-- 1. Merchant ID
-- 2. Merchant name
-- 3. Total transactions
-- Note: Only successful merchant transactions are considered.

SELECT
    m.merchant_id,
    m.merchant_name,
    COUNT(t.transaction_id) AS total_transactions
FROM merchants AS m
INNER JOIN transactions AS t
    ON m.merchant_id = t.receiver_id
WHERE t.status = 'Success'
  AND t.receiver_type = 'Merchant'
GROUP BY
    m.merchant_id,
    m.merchant_name
ORDER BY total_transactions DESC;


-- 4. How does merchant transaction performance vary by payment status?
-- Analysis:
-- Metrics:
-- 1. Payment status
-- 2. Number of transactions
-- 3. Number of unique merchants
-- 4. Transaction percentage
-- 5. Total transaction value
--
-- Note: All merchant transaction statuses are considered.
-- Transaction percentage is calculated against total merchant transactions.

SELECT
    status,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT receiver_id) AS unique_merchants,
    ROUND(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM transactions
            WHERE receiver_type = 'Merchant'
        ), 2
    ) AS transaction_percentage,
    ROUND(SUM(amount), 2) AS total_transaction_value
FROM transactions
WHERE receiver_type = 'Merchant'
GROUP BY status
ORDER BY total_transactions DESC;

