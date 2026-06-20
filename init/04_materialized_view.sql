CREATE MATERIALIZED VIEW IF NOT EXISTS daily_revenue_stats AS
WITH daily_revenue AS (
    SELECT
        created_at::date AS day,
        SUM(amount) AS daily_revenue
    FROM orders
    WHERE created_at >= CURRENT_DATE - INTERVAL '90 days'
    GROUP BY created_at::date
)
SELECT
    day,
    daily_revenue,
    ROUND(AVG(daily_revenue) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS rolling_7d_avg
FROM daily_revenue
ORDER BY day;

CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_daily_revenue_day ON daily_revenue_stats(day);

ANALYZE daily_revenue_stats;
