DO $$
DECLARE
    total_users INT := 200000;
    total_orders INT := 1000000;
    start_ts TIMESTAMP;
BEGIN
    RAISE NOTICE 'Starting user seeding (200,000 users)...';
    start_ts := clock_timestamp();

    INSERT INTO users (user_id, email, cohort_month, referred_by)
    SELECT
        gs,
        'user' || gs || '@example.com',
        (DATE '2024-01-01' + (random() * 700)::int * INTERVAL '1 day')::date,
        CASE
            WHEN random() < 0.3 AND gs > 1 THEN (random() * (gs - 1) + 1)::int
            ELSE NULL
        END
    FROM generate_series(1, total_users) AS gs;

    RAISE NOTICE 'User base inserted: 200,000 rows in %', clock_timestamp() - start_ts;

    RAISE NOTICE 'Starting order seeding (1,000,000 orders)...';
    start_ts := clock_timestamp();

    INSERT INTO orders (order_id, user_id, product_id, amount, status, created_at, updated_at)
    SELECT
        gen_random_uuid(),
        (CASE
            WHEN random() < 0.8 THEN (random() * 40000 + 1)::int
            ELSE (random() * 160000 + 40001)::int
        END) AS user_id,
        (random() * 1000 + 1)::int,
        ROUND((random() * 500 + 5)::numeric, 2),
        (CASE
            WHEN random() < 0.75 THEN 'completed'
            WHEN random() < 0.90 THEN 'pending'
            ELSE 'cancelled'
        END),
        NOW() - (random() * 730)::int * INTERVAL '1 day',
        NOW() - (random() * 730)::int * INTERVAL '1 day'
    FROM generate_series(1, total_orders);

    RAISE NOTICE 'Order seeding complete: 1,000,000 rows in %', clock_timestamp() - start_ts;
END $$;
