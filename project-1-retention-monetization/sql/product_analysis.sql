SET search_path TO product_analytics;

-- 1) Users table
CREATE TABLE IF NOT EXISTS users (
  user_id           BIGINT PRIMARY KEY,
  signup_ts         TIMESTAMP NOT NULL,
  country           TEXT,
  acquisition_channel TEXT,
  device_type       TEXT
);

-- 2) Events table (production-like event log)
CREATE TABLE IF NOT EXISTS events (
  event_id          BIGSERIAL PRIMARY KEY,
  user_id           BIGINT NOT NULL REFERENCES users(user_id),
  event_ts          TIMESTAMP NOT NULL,
  event_name        TEXT NOT NULL,              -- signup/ onboarding_complete/ first_session/ referral_sent/ payment_success
  session_id        TEXT,
  source            TEXT,                       -- app/ web
  metadata          JSONB
);

-- 3) Payments table (optional for later LTV/ARPU)
CREATE TABLE IF NOT EXISTS payments (
  payment_id        BIGSERIAL PRIMARY KEY,
  user_id           BIGINT NOT NULL REFERENCES users(user_id),
  payment_ts        TIMESTAMP NOT NULL,
  amount_usd        NUMERIC(10,2) NOT NULL,
  plan              TEXT,
  is_refund         BOOLEAN NOT NULL DEFAULT FALSE
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_events_user_ts ON events(user_id, event_ts);
CREATE INDEX IF NOT EXISTS idx_events_name_ts ON events(event_name, event_ts);
CREATE INDEX IF NOT EXISTS idx_payments_user_ts ON payments(user_id, payment_ts);

-- User registration date
SET search_path TO product_analytics;

WITH signup AS (
    SELECT
        user_id,
        DATE(signup_ts) AS signup_date
    FROM users
)
SELECT COUNT(*) FROM signup;

-- Users activity
WITH signup AS (
    SELECT
        user_id,
        DATE(signup_ts) AS signup_date
    FROM users
),
activity AS (
    SELECT
        e.user_id,
        DATE(e.event_ts) AS activity_date
    FROM events e
    WHERE e.event_name = 'session_start'
)
SELECT
    s.signup_date,
    a.activity_date,
    (a.activity_date - s.signup_date) AS days_after_signup,
    COUNT(DISTINCT s.user_id) AS active_users
FROM signup s
JOIN activity a
    ON s.user_id = a.user_id
GROUP BY 1,2,3
ORDER BY 1,3;

-- D1/ D7/ D30 Retention
WITH signup AS (
    SELECT
        user_id,
        DATE(signup_ts) AS signup_date
    FROM users
),
activity AS (
    SELECT DISTINCT
        e.user_id,
        DATE(e.event_ts) AS activity_date
    FROM events e
    WHERE e.event_name = 'session_start'
),
cohort AS (
    SELECT
        s.user_id,
        s.signup_date,
        a.activity_date,
        (a.activity_date - s.signup_date) AS days_after_signup
    FROM signup s
    LEFT JOIN activity a
        ON s.user_id = a.user_id
)
SELECT
    signup_date,
    COUNT(DISTINCT user_id) AS cohort_size,
    COUNT(DISTINCT CASE WHEN days_after_signup = 1 THEN user_id END) * 1.0
        / COUNT(DISTINCT user_id) AS retention_d1,
    COUNT(DISTINCT CASE WHEN days_after_signup = 7 THEN user_id END) * 1.0
        / COUNT(DISTINCT user_id) AS retention_d7,
    COUNT(DISTINCT CASE WHEN days_after_signup = 30 THEN user_id END) * 1.0
        / COUNT(DISTINCT user_id) AS retention_d30
FROM cohort
GROUP BY signup_date
ORDER BY signup_date;

-- Retention - acquisition_channel
WITH signup AS (
    SELECT
        user_id,
        DATE(signup_ts) AS signup_date,
        acquisition_channel
    FROM users
),
activity AS (
    SELECT DISTINCT
        user_id,
        DATE(event_ts) AS activity_date
    FROM events
    WHERE event_name = 'session_start'
),
cohort AS (
    SELECT
        s.user_id,
        s.acquisition_channel,
        (a.activity_date - s.signup_date) AS days_after_signup
    FROM signup s
    LEFT JOIN activity a
        ON s.user_id = a.user_id
)
SELECT
    acquisition_channel,
    COUNT(DISTINCT user_id) AS users,
    COUNT(DISTINCT CASE WHEN days_after_signup = 7 THEN user_id END) * 1.0
        / COUNT(DISTINCT user_id) AS retention_d7
FROM cohort
GROUP BY acquisition_channel
ORDER BY retention_d7 DESC;

-- Payment funnel
SET search_path TO product_analytics;

WITH signup AS (
  SELECT user_id, DATE(signup_ts) AS signup_date, acquisition_channel
  FROM users
),
onboard AS (
  SELECT DISTINCT user_id
  FROM events
  WHERE event_name = 'onboarding_complete'
),
active_d7 AS (
  SELECT DISTINCT e.user_id
  FROM events e
  JOIN users u ON u.user_id = e.user_id
  WHERE e.event_name = 'session_start'
    AND DATE(e.event_ts) = DATE(u.signup_ts) + 7
),
paid AS (
  SELECT DISTINCT user_id
  FROM payments
  WHERE is_refund = FALSE
)
SELECT
  s.acquisition_channel,
  COUNT(DISTINCT s.user_id)                                AS signups,
  COUNT(DISTINCT o.user_id)                                AS onboarded,
  COUNT(DISTINCT a.user_id)                                AS active_d7,
  COUNT(DISTINCT p.user_id)                                AS paid_users,
  COUNT(DISTINCT p.user_id) * 1.0 / COUNT(DISTINCT s.user_id) AS signup_to_paid
FROM signup s
LEFT JOIN onboard o ON o.user_id = s.user_id
LEFT JOIN active_d7 a ON a.user_id = s.user_id
LEFT JOIN paid p ON p.user_id = s.user_id
GROUP BY s.acquisition_channel
ORDER BY signup_to_paid DESC;

-- ARPU
SET search_path TO product_analytics;

SELECT
  u.acquisition_channel,
  SUM(p.amount_usd) / COUNT(DISTINCT u.user_id) AS arpu
FROM users u
LEFT JOIN payments p
  ON p.user_id = u.user_id
 AND p.is_refund = FALSE
GROUP BY u.acquisition_channel
ORDER BY arpu DESC;

-- LTV
SET search_path TO product_analytics;

WITH pay_30d AS (
  SELECT
    u.user_id,
    u.acquisition_channel,
    SUM(p.amount_usd) AS revenue_30d
  FROM users u
  LEFT JOIN payments p
    ON p.user_id = u.user_id
   AND p.is_refund = FALSE
   AND DATE(p.payment_ts) <= DATE(u.signup_ts) + 30
  GROUP BY u.user_id, u.acquisition_channel
)
SELECT
  acquisition_channel,
  AVG(revenue_30d) AS ltv_30d
FROM pay_30d
GROUP BY acquisition_channel
ORDER BY ltv_30d DESC;



