-- 1. What is the overall UPI transaction performance?.
-- Analysis:      
--            Total transactions, total value, average, minimum and maximum amount.
SELECT
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_transaction_amount,
    ROUND(AVG(amount), 2) AS average_transaction_amount,
    ROUND(MIN(amount), 2) AS minimum_transaction_value,
    ROUND(MAX(amount), 2) AS maximum_transaction_value
FROM transactions;


-- 2. How effectively are UPI transactions being processed?
-- Analysis:
--            Success, failure and pending counts, percentages and transaction values.
SELECT
    status,
    COUNT(*) AS number_of_transactions,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM transactions), 2
    ) AS transaction_percentage,

    ROUND(SUM(amount), 2) AS transaction_value

FROM transactions
GROUP BY status
ORDER BY number_of_transactions DESC;
     
     
-- 3. How actively are registered users using the UPI system?.
-- Analysis:
--            Registered, active and inactive users and activity percentage.


WITH user_activity AS (
    SELECT
        u.user_id,
        COUNT(t.transaction_id) AS transaction_count
    FROM users u
    LEFT JOIN transactions t
        ON u.user_id = t.user_id
    GROUP BY u.user_id
)
SELECT
    COUNT(*) AS total_registered_users,

    SUM(CASE
        WHEN transaction_count > 0 THEN 1
        ELSE 0
    END) AS active_users,

    SUM(CASE
        WHEN transaction_count = 0 THEN 1
        ELSE 0
    END) AS inactive_users,

    ROUND(
        SUM(CASE WHEN transaction_count > 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS active_user_percentage,

    ROUND(
        SUM(CASE WHEN transaction_count = 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS inactive_user_percentage

FROM user_activity;


-- 4. What types of UPI transactions are most common?.
-- Analysis:
--            Transaction count and value by type.
select 
      transaction_type,
      count(*) as number_of_transactions,
      round(sum(amount),2) as total_transaction_value,
      round(avg(amount),2) as average_transaction_value
from transactions 
      group by transaction_type 
      order by number_of_transactions desc;


-- 5.Which payment apps are most frequently used?.
-- Analysis:
-- App usage, transaction count,percentage,average value and total value,.
select 
      payment_app,
      count(*) as number_of_transactions,
      round(count(*) * 100.00 / ( select count(*) from transactions),2) as app_usage_percentage,
      round(sum(amount),2) as total_transaction_value, 
      round(avg(amount),2) as average_transaction_value
from transactions 
      group by payment_app 
      order by number_of_transactions desc;


-- 6. Which devices are commonly used for UPI transactions?.
-- Analysis:
--            Device usage and transaction value.
select 
      device_type,
      count(*) as number_of_transactions,
      round(count(*) * 100.00 / (select count(*) from transactions),2) as percentage_of_usage,
      round(sum(amount),2) as total_transaction_value,
      round(avg(amount),2) as average_transaction_value
from transactions 
      group by device_type 
      order by number_of_transactions desc;


-- 7. When do users perform the most UPI transactions?.
-- Analysis:
--            Weekday, weekend, day-of-week and hourly patterns.

-- Analysis A:
SELECT
    CASE
        WHEN is_weekend = 0 THEN 'Weekday'
        WHEN is_weekend = 1 THEN 'Weekend'
        ELSE 'Unknown'
    END AS day_type,

    COUNT(*) AS total_transactions,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM transactions), 2
    ) AS transaction_percentage,

    ROUND(SUM(amount), 2) AS total_transaction_value

FROM transactions
GROUP BY is_weekend
ORDER BY total_transactions DESC;

-- Analysis B – Day-of-week transaction activity:
-- Business objective: Identify which days have the highest transaction activity and transaction value.
SELECT
    day_of_week,
    COUNT(*) AS total_transactions,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM transactions), 2
    ) AS transaction_percentage,

    ROUND(SUM(amount), 2) AS total_transaction_value,

    ROUND(AVG(amount), 2) AS average_transaction_value

FROM transactions
GROUP BY day_of_week
ORDER BY
    CASE day_of_week
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END;


-- Analysis C – Hourly transaction activity:
-- Business objective: Identify the busiest hours and understand transaction patterns throughout the day
SELECT
    CONCAT(LPAD(hour_of_day, 2, '0'), ':00') AS transaction_hour,

    COUNT(*) AS total_transactions,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM transactions), 2
    ) AS transaction_percentage,

    ROUND(SUM(amount), 2) AS total_transaction_value,

    ROUND(AVG(amount), 2) AS average_transaction_value

FROM transactions
GROUP BY hour_of_day
ORDER BY hour_of_day;


-- Analysis D:
-- Additional analysis – Top 3 busiest hours
WITH hourly_analysis AS (
    SELECT
        hour_of_day,
        COUNT(*) AS total_transactions,

        DENSE_RANK() OVER (
            ORDER BY COUNT(*) DESC
        ) AS hour_rank

    FROM transactions
    GROUP BY hour_of_day
)
SELECT
    CONCAT(LPAD(hour_of_day, 2, '0'), ':00') AS transaction_hour,
    total_transactions,
    hour_rank
FROM hourly_analysis
WHERE hour_rank <= 3
ORDER BY hour_rank;


-- 8. How frequently are recurring payments used?.
-- Analysis:
-- Recurring vs non-recurring transaction count and value.
SELECT
    CASE
        WHEN recurring_payment_flag = 1 THEN 'Recurring'
        WHEN recurring_payment_flag = 0 THEN 'Non-Recurring'
        ELSE 'Unknown'
    END AS payment_type,

    COUNT(*) AS total_transactions,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM transactions), 2
    ) AS transaction_percentage,

    ROUND(SUM(amount), 2) AS total_transaction_value,

    ROUND(AVG(amount), 2) AS average_transaction_value

FROM transactions
GROUP BY recurring_payment_flag
ORDER BY total_transactions DESC;


-- 9. How does UPI transaction activity change month by month?
-- Analysis:
-- Monthly transaction count, total value and average value.

SELECT
    MONTHNAME(`timestamp`) AS transaction_month,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_transaction_value,
    ROUND(AVG(amount), 2) AS average_transaction_value
FROM transactions
GROUP BY
    MONTH(`timestamp`),
    MONTHNAME(`timestamp`)
ORDER BY MONTH(`timestamp`);
