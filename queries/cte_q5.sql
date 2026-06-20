WITH user_lifetime AS (
    SELECT
        user_id,
        SUM(amount) AS total_spend
    FROM orders
    GROUP BY user_id
)
SELECT
    o.order_id,
    o.user_id,
    o.amount,
    ROUND((o.amount / ul.total_spend) * 100, 2) AS lifetime_share_pct
FROM orders o
INNER JOIN user_lifetime ul ON o.user_id = ul.user_id
ORDER BY o.user_id, o.order_id;
