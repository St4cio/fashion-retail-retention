-- ============================================================
-- Fashion & Retail Customer Retention Analysis
-- RFM (Recency, Frequency, Monetary) Segmentation
-- Dialect: standard SQL (tested on SQLite / BigQuery compatible)
-- ============================================================
-- Goal: score every customer on how recently they purchased,
-- how often, and how much they spend, then bucket them into
-- actionable retention segments.
-- ============================================================

-- Reference date = the most recent order in the dataset.
-- Recency is measured in days before that date (smaller = more recent).

WITH reference AS (
    SELECT MAX(order_date) AS max_date
    FROM transactions
),

-- Step 1: one row per customer with raw R, F, M values
customer_rfm AS (
    SELECT
        t.customer_id,
        t.customer_name,
        CAST(julianday((SELECT max_date FROM reference)) - julianday(MAX(t.order_date)) AS INT) AS recency_days,
        COUNT(DISTINCT t.order_id)                       AS frequency,
        ROUND(SUM(t.line_total), 2)                      AS monetary
    FROM transactions t
    GROUP BY t.customer_id, t.customer_name
),

-- Step 2: score each dimension 1-4 using quartiles (NTILE)
-- Recency is reversed: more recent (lower days) = higher score.
rfm_scored AS (
    SELECT
        customer_id,
        customer_name,
        recency_days,
        frequency,
        monetary,
        5 - NTILE(4) OVER (ORDER BY recency_days)          AS r_score,  -- reverse
        NTILE(4) OVER (ORDER BY frequency)                 AS f_score,
        NTILE(4) OVER (ORDER BY monetary)                  AS m_score
    FROM customer_rfm
)

-- Step 3: combine scores and assign a retention segment
SELECT
    customer_id,
    customer_name,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) AS rfm_total,
    CASE
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 2                  THEN 'Loyal Customers'
        WHEN r_score >= 3 AND f_score = 1                   THEN 'New / Promising'
        WHEN r_score = 2 AND f_score >= 2                   THEN 'Needs Attention'
        WHEN r_score = 1 AND f_score >= 3                   THEN 'At Risk (was valuable)'
        WHEN r_score = 1 AND m_score >= 3                   THEN 'Cant Lose Them'
        ELSE 'Hibernating / Lost'
    END AS segment
FROM rfm_scored
ORDER BY rfm_total DESC, monetary DESC;
