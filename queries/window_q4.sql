WITH bucket_counts AS (
    SELECT
        user_id,
        CASE WHEN created_at >= CURRENT_DATE - INTERVAL '30 days' THEN 1
             WHEN created_at >= CURRENT_DATE - INTERVAL '60 days' THEN 0
        END AS bucket,
        COUNT(*) AS cnt
    FROM orders
    WHERE created_at >= CURRENT_DATE - INTERVAL '60 days'
    GROUP BY user_id,
        CASE WHEN created_at >= CURRENT_DATE - INTERVAL '30 days' THEN 1
             WHEN created_at >= CURRENT_DATE - INTERVAL '60 days' THEN 0
        END
),
user_buckets_filled AS (
    SELECT
        u.user_id,
        b.bucket,
        COALESCE(bc.cnt, 0) AS cnt
    FROM (SELECT DISTINCT user_id FROM orders WHERE created_at >= CURRENT_DATE - INTERVAL '60 days') u
    CROSS JOIN (VALUES (0), (1)) AS b(bucket)
    LEFT JOIN bucket_counts bc ON u.user_id = bc.user_id AND b.bucket = bc.bucket
),
with_lag AS (
    SELECT
        user_id,
        bucket,
        cnt,
        LAG(cnt) OVER (PARTITION BY user_id ORDER BY bucket ASC) AS prev_cnt
    FROM user_buckets_filled
)
SELECT
    user_id,
    cnt AS orders_last_30d,
    prev_cnt AS orders_prev_30d
FROM with_lag
WHERE bucket = 1 AND cnt < prev_cnt
ORDER BY user_id;
