-- Sanity checks

SET search_path TO product_analytics;

-- A) How many users assigned, by variant?
SELECT
  experiment_name,
  variant,
  COUNT(*) AS users
FROM ab_assignments
WHERE experiment_name = 'paid_search_onboarding_v1'
GROUP BY 1,2
ORDER BY 1,2;

-- B) Confirm all assigned users are paid_search
SELECT
  COUNT(*) AS non_paid_search_assigned
FROM ab_assignments a
JOIN users u ON u.user_id = a.user_id
WHERE a.experiment_name = 'paid_search_onboarding_v1'
  AND u.acquisition_channel <> 'paid_search';

-- C) Basic balance check on signup date (optional quick look)
SELECT
  a.variant,
  DATE(u.signup_ts) AS signup_date,
  COUNT(*) AS users
FROM ab_assignments a
JOIN users u ON u.user_id = a.user_id
WHERE a.experiment_name = 'paid_search_onboarding_v1'
GROUP BY 1,2
ORDER BY 2,1;