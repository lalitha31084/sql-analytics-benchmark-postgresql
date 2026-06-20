WITH RECURSIVE referral_chain AS (
    SELECT
        user_id,
        referred_by,
        1 AS chain_depth
    FROM users
    WHERE user_id IN (
        SELECT user_id
        FROM orders
        GROUP BY user_id
        ORDER BY COUNT(*) DESC
        LIMIT 100
    )

    UNION ALL

    SELECT
        u.user_id,
        u.referred_by,
        rc.chain_depth + 1
    FROM users u
    INNER JOIN referral_chain rc ON u.user_id = rc.referred_by
)
SELECT
    user_id,
    MAX(chain_depth) AS chain_depth
FROM referral_chain
GROUP BY user_id
ORDER BY chain_depth DESC, user_id;
