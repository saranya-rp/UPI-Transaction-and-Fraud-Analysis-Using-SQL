# User Behaviour Analysis

-- Business objective:
-- Understand how customers use the UPI platform, identify valuable customers
-- and discover differences in transaction behaviour across user groups.


-- 1. Which users are the most active on the UPI platform?
-- Analysis:
-- Transaction frequency and total transaction amount per user.
-- Metrics:
-- 1. User ID
-- 2. Total number of transactions
-- 3. Total transaction amount
-- 4. Average transaction amount
--
-- Note: All transaction statuses are included.
-- Transaction amounts represent attempted transaction amounts.

SELECT
    user_id,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_transaction_amount,
    ROUND(AVG(amount), 2) AS average_transaction_amount
FROM transactions
GROUP BY user_id
ORDER BY total_transactions DESC;


-- 2. Which users contribute the highest transaction value?
-- Analysis:
-- Identify the top 10 high-value users based on successful transactions.

SELECT
    user_id,
    ROUND(SUM(amount), 2) AS total_transaction_value
FROM transactions
WHERE status = 'Success'
GROUP BY user_id
ORDER BY total_transaction_value DESC
LIMIT 10;


-- 3. How does UPI transaction behaviour vary across city tiers?
-- Analysis:
-- Transaction count, user count and transaction amount by city tier.
--
-- Note: All transaction statuses are included.
-- Transaction amounts represent attempted transaction amounts.

SELECT
    user_city_tier,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT user_id) AS users_count,
    ROUND(SUM(amount), 2) AS total_transaction_amount,
    ROUND(AVG(amount), 2) AS average_transaction_amount
FROM transactions
GROUP BY user_city_tier
ORDER BY total_transactions DESC;


-- 4. How does KYC status relate to user transaction behaviour?
-- Analysis:
-- Users, transaction count, total and average transaction amount by KYC status.
--
-- Note: All transaction statuses are included.
-- Transaction amounts represent attempted transaction amounts.

SELECT
    user_kyc_status,
    COUNT(DISTINCT user_id) AS unique_users,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_transaction_amount,
    ROUND(AVG(amount), 2) AS average_transaction_amount
FROM transactions
GROUP BY user_kyc_status
ORDER BY total_transactions DESC;


-- 5. Which users experience the highest number of failed transactions?
-- Analysis:
-- User-level failed transaction counts and failure rates.
--
-- Failure rate = (Failed transactions / Total transactions) * 100

SELECT
    user_id,
    COUNT(*) AS total_transactions,

    SUM(
        CASE
            WHEN status = 'Failed' THEN 1
            ELSE 0
        END
    ) AS failed_transactions,

    ROUND(
        SUM(
            CASE
                WHEN status = 'Failed' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS failure_rate_percentage

FROM transactions
GROUP BY user_id
HAVING failed_transactions > 0
ORDER BY
    failed_transactions DESC,
    failure_rate_percentage DESC;
