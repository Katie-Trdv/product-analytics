-- Primary metric: D7 retention by variant
-- Definition: user has a session_start exactly on signup_date + 7

SET search_path TO product_analytics;

WITH base AS (
  SELECT
    a.variant,
    u.user_id,
    DATE(u.signup_ts) AS signup_date
  FROM ab_assignments a
  JOIN users u ON u.user_id = a.user_id
  WHERE a.experiment_name = 'paid_search_onboarding_v1'
),
d7_active AS (
  SELECT DISTINCT
    b.user_id
  FROM base b
  JOIN events e ON e.user_id = b.user_id
  WHERE e.event_name = 'session_start'
    AND DATE(e.event_ts) = b.signup_date + 7
)
SELECT
  b.variant,
  COUNT(*) AS users,
  COUNT(d.user_id) AS d7_active_users,
  (COUNT(d.user_id) * 1.0 / COUNT(*)) AS d7_retention
FROM base b
LEFT JOIN d7_active d ON d.user_id = b.user_id
GROUP BY 1
ORDER BY 1;