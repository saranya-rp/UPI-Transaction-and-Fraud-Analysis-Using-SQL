-- Fraud Analysis:
-- Business objective: 
--                    Understand the extent of fraudulent UPI transactions, identify where fraud occurs and measure its financial impact.


-- Fraud label validation:
SELECT
    COUNT(*) AS total_transactions,

    COUNT(f.transaction_id) AS matched_fraud_labels,

    SUM(
        CASE
            WHEN f.transaction_id IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_fraud_labels,

    SUM(
        CASE
            WHEN f.transaction_id IS NOT NULL
             AND (t.is_fraud IS NULL OR f.is_fraud IS NULL)
            THEN 1
            ELSE 0
        END
    ) AS null_fraud_flags,

    SUM(
        CASE
            WHEN f.transaction_id IS NOT NULL
             AND t.is_fraud <> f.is_fraud
            THEN 1
            ELSE 0
        END
    ) AS fraud_flag_mismatches

FROM transactions t
LEFT JOIN fraud_labels f
    ON t.transaction_id = f.transaction_id;


-- 1. What is the overall fraud situation in the UPI payment system?.
-- Analysis:
--          We will calculate fraud count, non-fraud count, fraud percentage and financial impact together.
SELECT
    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    SUM(CASE
        WHEN is_fraud = 0 THEN 1
        ELSE 0
    END) AS non_fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS total_fraud_transaction_value,

    ROUND(
        AVG(CASE
            WHEN is_fraud = 1 THEN amount
        END), 2
    ) AS average_fraud_transaction_value

FROM transactions;


-- 2. Which payment apps experience the highest fraudulent activity?.
-- Metrics: Payment app, total transactions, fraud transactions, fraud percentage and fraudulent transaction value.
SELECT
    payment_app,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS fraud_transaction_value

FROM transactions

GROUP BY payment_app

ORDER BY fraudulent_transactions DESC;


-- 3. During which hours do most fraudulent transactions occur?.
-- Metrics: Transaction hour, total transactions, fraudulent transactions, fraud percentage and fraud transaction value.
SELECT
    CONCAT(LPAD(hour_of_day, 2, '0'), ':00') AS transaction_hour,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS fraud_transaction_value

FROM transactions
GROUP BY hour_of_day
ORDER BY fraudulent_transactions DESC;


-- 4. Are transactions from new devices more likely to be fraudulent?.
-- Metrics: Device status, total transactions, fraudulent transactions, fraud percentage and fraudulent transaction value.
SELECT
    CASE
        WHEN new_device_flag = 1 THEN 'New Device'
        WHEN new_device_flag = 0 THEN 'Previously Used Device'
        ELSE 'Unknown'
    END AS device_status,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS fraud_transaction_value

FROM transactions
GROUP BY new_device_flag
ORDER BY fraudulent_transactions DESC;

-- 5. How does IP location mismatch relate to fraudulent transactions?.
-- Metrics: IP mismatch status, total transactions, fraudulent transactions, fraud percentage and fraudulent transaction value.
SELECT
    CASE
        WHEN ip_location_mismatch = 1 THEN 'Location Mismatch'
        WHEN ip_location_mismatch = 0 THEN 'No Location Mismatch'
        ELSE 'Unknown'
    END AS ip_location_status,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS fraud_transaction_value

FROM transactions
GROUP BY ip_location_mismatch
ORDER BY fraudulent_transactions DESC;


-- 6. Which users have the highest number of fraudulent transactions?.
-- Metrics: User ID, total transactions, fraudulent transactions, fraud rate and fraudulent transaction value.
SELECT
    user_id,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS fraud_transaction_value

FROM transactions
GROUP BY user_id

HAVING fraudulent_transactions > 0

ORDER BY
    fraudulent_transactions DESC,
    fraud_percentage DESC

LIMIT 10;


-- 7. Is there a relationship between failed payment attempts and fraudulent transactions?.
-- Metrics: Failed attempt group, total transactions, fraudulent transactions, fraud percentage and fraud transaction value.
WITH attempt_analysis AS (
    SELECT
        CASE
            WHEN failed_attempts_last_24h IS NULL THEN 'Unknown'
            WHEN failed_attempts_last_24h = 0 THEN '0 Attempts'
            WHEN failed_attempts_last_24h = 1 THEN '1 Attempt'
            WHEN failed_attempts_last_24h = 2 THEN '2 Attempts'
            ELSE '3+ Attempts'
        END AS failed_attempt_group,

        failed_attempts_last_24h,
        amount,
        is_fraud

    FROM transactions
)

SELECT
    failed_attempt_group,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS fraud_transaction_value

FROM attempt_analysis

GROUP BY failed_attempt_group

ORDER BY
    CASE failed_attempt_group
        WHEN '0 Attempts' THEN 1
        WHEN '1 Attempt' THEN 2
        WHEN '2 Attempts' THEN 3
        WHEN '3+ Attempts' THEN 4
        ELSE 5
    END;


-- Fraud Risk Analysis:
-- Analysis:
-- Business objective: Identify transaction characteristics and combinations of indicators that are associated with fraudulent activity.


-- 8. How does the number of suspicious indicators relate to fraud?.
-- Objective: Determine whether transactions with multiple suspicious indicators have a higher fraud rate.
WITH suspicious_analysis AS (
    SELECT
        transaction_id,
        amount,
        is_fraud,

        (CASE
            WHEN new_device_flag = 1 THEN 1
            ELSE 0
        END
        +
        CASE
            WHEN ip_location_mismatch = 1 THEN 1
            ELSE 0
        END
        +
        CASE
            WHEN failed_attempts_last_24h > 0 THEN 1
            ELSE 0
        END) AS suspicious_indicator_count

    FROM transactions
)

SELECT
    suspicious_indicator_count,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS fraud_transaction_value

FROM suspicious_analysis

GROUP BY suspicious_indicator_count
ORDER BY suspicious_indicator_count;


-- 9. Are high transaction velocities associated with fraudulent activity?.
-- Objective: Investigate whether transactions with higher transaction velocity have greater fraud activity.
WITH velocity_analysis AS (
    SELECT
        transaction_id,
        transaction_velocity,
        amount,
        is_fraud,

        NTILE(4) OVER (
            ORDER BY transaction_velocity
        ) AS velocity_quartile

    FROM transactions
    WHERE transaction_velocity IS NOT NULL
)

SELECT
    velocity_quartile,

    COUNT(*) AS total_transactions,

    ROUND(MIN(transaction_velocity), 2) AS minimum_velocity,

    ROUND(MAX(transaction_velocity), 2) AS maximum_velocity,

    ROUND(AVG(transaction_velocity), 2) AS average_velocity,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage

FROM velocity_analysis

GROUP BY velocity_quartile
ORDER BY velocity_quartile;


-- 10. Are unusual transaction amounts associated with fraud?.
-- Objective: Investigate whether transactions with higher amount deviation scores have a greater likelihood of being flagged as fraud.
WITH amount_analysis AS (
    SELECT
        transaction_id,
        amount,
        amount_deviation_score,
        is_fraud,

        NTILE(4) OVER (
            ORDER BY amount_deviation_score
        ) AS deviation_quartile

    FROM transactions
    WHERE amount_deviation_score IS NOT NULL
)

SELECT
    deviation_quartile,

    COUNT(*) AS total_transactions,

    ROUND(MIN(amount_deviation_score), 4) AS minimum_deviation_score,

    ROUND(MAX(amount_deviation_score), 4) AS maximum_deviation_score,

    ROUND(AVG(amount), 2) AS average_transaction_amount,

    SUM(CASE
        WHEN is_fraud = 1 THEN 1
        ELSE 0
    END) AS fraudulent_transactions,

    ROUND(
        SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fraud_percentage,

    ROUND(
        SUM(CASE
            WHEN is_fraud = 1 THEN amount
            ELSE 0
        END), 2
    ) AS fraud_transaction_value

FROM amount_analysis

GROUP BY deviation_quartile
ORDER BY deviation_quartile;


-- 11. Which transactions show multiple suspicious characteristics?.
-- Objective: Identify individual transactions that have several suspicious characteristics simultaneously.
WITH velocity_quartiles AS (
    SELECT
        transaction_id,
        NTILE(4) OVER (
            ORDER BY transaction_velocity
        ) AS velocity_quartile
    FROM transactions
    WHERE transaction_velocity IS NOT NULL
),

deviation_quartiles AS (
    SELECT
        transaction_id,
        NTILE(4) OVER (
            ORDER BY amount_deviation_score
        ) AS deviation_quartile
    FROM transactions
    WHERE amount_deviation_score IS NOT NULL
),

transaction_indicators AS (
    SELECT
        t.transaction_id,
        t.user_id,
        t.receiver_id,
        t.amount,
        t.`timestamp`,
        t.status,
        t.is_fraud,

        CASE
            WHEN t.new_device_flag = 1 THEN 1
            ELSE 0
        END AS new_device_indicator,

        CASE
            WHEN t.ip_location_mismatch = 1 THEN 1
            ELSE 0
        END AS ip_mismatch_indicator,

        CASE
            WHEN t.failed_attempts_last_24h > 0 THEN 1
            ELSE 0
        END AS failed_attempt_indicator,

        CASE
            WHEN v.velocity_quartile = 4 THEN 1
            ELSE 0
        END AS high_velocity_indicator,

        CASE
            WHEN d.deviation_quartile = 4 THEN 1
            ELSE 0
        END AS high_deviation_indicator

    FROM transactions t

    LEFT JOIN velocity_quartiles v
        ON t.transaction_id = v.transaction_id

    LEFT JOIN deviation_quartiles d
        ON t.transaction_id = d.transaction_id
),

scored_transactions AS (
    SELECT
        *,

        (
            new_device_indicator
            + ip_mismatch_indicator
            + failed_attempt_indicator
            + high_velocity_indicator
            + high_deviation_indicator
        ) AS suspicious_indicator_count,

        CONCAT_WS(', ',

            CASE
                WHEN new_device_indicator = 1
                THEN 'New device'
            END,

            CASE
                WHEN ip_mismatch_indicator = 1
                THEN 'IP location mismatch'
            END,

            CASE
                WHEN failed_attempt_indicator = 1
                THEN 'Recent failed attempts'
            END,

            CASE
                WHEN high_velocity_indicator = 1
                THEN 'High transaction velocity'
            END,

            CASE
                WHEN high_deviation_indicator = 1
                THEN 'High amount deviation'
            END

        ) AS suspicious_signals

    FROM transaction_indicators
)

SELECT
    transaction_id,
    user_id,
    receiver_id,
    amount,
    `timestamp`,
    status,
    is_fraud,
    suspicious_indicator_count,
    suspicious_signals

FROM scored_transactions

WHERE suspicious_indicator_count >= 3

ORDER BY
    suspicious_indicator_count DESC,
    is_fraud DESC;
