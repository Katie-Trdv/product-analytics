-- Secondary metric: conversion to payment within 30 days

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
paid_30d AS (
  SELECT DISTINCT
    b.user_id
  FROM base b
  JOIN payments p ON p.user_id = b.user_id
  WHERE p.is_refund = FALSE
    AND DATE(p.payment_ts) <= b.signup_date + 30
)
SELECT
  b.variant,
  COUNT(*) AS users,
  COUNT(p.user_id) AS paid_users_30d,
  (COUNT(p.user_id) * 1.0 / COUNT(*)) AS pay_conversion_30d
FROM base b
LEFT JOIN paid_30d p ON p.user_id = b.user_id
GROUP BY 1
ORDER BY 1;