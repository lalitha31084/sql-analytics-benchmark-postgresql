WITH recent_30 AS (
    SELECT
        user_id,
        COUNT(*) AS orders_last_30d
    FROM orders
    WHERE created_at >= CURRENT_DATE - INTERVAL '30 days'
    GROUP BY user_id
),
previous_30 AS (
    SELECT
        user_id,
        COUNT(*) AS orders_prev_30d
    FROM orders
    WHERE created_at >= CURRENT_DATE - INTERVAL '60 days'
      AND created_at < CURRENT_DATE - INTERVAL '30 days'
    GROUP BY user_id
)
SELECT
    COALESCE(r.user_id, p.user_id) AS user_id,
    COALESCE(r.orders_last_30d, 0) AS orders_last_30d,
    COALESCE(p.orders_prev_30d, 0) AS orders_prev_30d
FROM recent_30 r
FULL OUTER JOIN previous_30 p ON r.user_id = p.user_id
WHERE COALESCE(r.orders_last_30d, 0) < COALESCE(p.orders_prev_30d, 0)
ORDER BY COALESCE(r.user_id, p.user_id);
