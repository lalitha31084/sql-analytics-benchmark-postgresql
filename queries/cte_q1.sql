WITH daily_revenue AS (
    SELECT
        created_at::date AS day,
        SUM(amount) AS daily_revenue
    FROM orders
    WHERE created_at >= CURRENT_DATE - INTERVAL '90 days'
    GROUP BY created_at::date
),
rolling_avg AS (
    SELECT
        a.day,
        a.daily_revenue,
        ROUND(
            (SELECT AVG(b.daily_revenue)
             FROM daily_revenue b
             WHERE b.day BETWEEN a.day - INTERVAL '6 days' AND a.day),
        2) AS rolling_7d_avg
    FROM daily_revenue a
)
SELECT *
FROM rolling_avg
ORDER BY day;
