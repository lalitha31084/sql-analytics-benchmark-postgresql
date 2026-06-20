WITH first_orders AS (
    SELECT user_id, MIN(created_at) AS first_order_date
    FROM orders
    GROUP BY user_id
),
last_orders AS (
    SELECT user_id, MAX(created_at) AS last_order_date
    FROM orders
    GROUP BY user_id
),
first_details AS (
    SELECT o.user_id, o.created_at AS first_order_date, o.amount AS first_order_amount
    FROM orders o
    INNER JOIN first_orders f ON o.user_id = f.user_id AND o.created_at = f.first_order_date
),
last_details AS (
    SELECT o.user_id, o.created_at AS last_order_date, o.amount AS last_order_amount
    FROM orders o
    INNER JOIN last_orders l ON o.user_id = l.user_id AND o.created_at = l.last_order_date
)
SELECT
    f.user_id,
    f.first_order_date,
    l.last_order_date,
    f.first_order_amount,
    l.last_order_amount
FROM first_details f
INNER JOIN last_details l ON f.user_id = l.user_id
ORDER BY f.user_id;
