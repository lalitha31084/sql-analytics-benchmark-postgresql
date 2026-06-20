-- Verification queries for core requirements

-- Req 1: Table existence and schema
SELECT 'users table exists' AS check_name, EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'users') AS passed;
SELECT 'orders table exists' AS check_name, EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'orders') AS passed;

-- Column types and constraints
SELECT 'users columns' AS check_name, column_name, data_type, is_nullable
FROM information_schema.columns WHERE table_name = 'users' ORDER BY ordinal_position;

SELECT 'orders columns' AS check_name, column_name, data_type, is_nullable
FROM information_schema.columns WHERE table_name = 'orders' ORDER BY ordinal_position;

-- Foreign keys
SELECT 'FK referrals' AS check_name, conname, pg_get_constraintdef(oid)
FROM pg_constraint WHERE conrelid = 'users'::regclass AND contype = 'f';

SELECT 'FK orders users' AS check_name, conname, pg_get_constraintdef(oid)
FROM pg_constraint WHERE conrelid = 'orders'::regclass AND contype = 'f';

-- Req 2: Data volume
SELECT 'user_count >= 200000' AS check_name, COUNT(*) >= 200000 AS passed, COUNT(*) AS actual_count FROM users;
SELECT 'order_count >= 1000000' AS check_name, COUNT(*) >= 1000000 AS passed, COUNT(*) AS actual_count FROM orders;

-- Req 9: Materialized view exists
SELECT 'MV daily_revenue_stats exists' AS check_name, COUNT(*) >= 1 AS passed
FROM pg_matviews WHERE matviewname = 'daily_revenue_stats';

-- Cohort month distribution
SELECT 'cohort_month range' AS check_name, MIN(cohort_month), MAX(cohort_month) FROM users;

-- Referral chain depth
SELECT 'referrals exist' AS check_name, COUNT(*) > 0 AS passed, COUNT(*) AS count_with_ref
FROM users WHERE referred_by IS NOT NULL;
