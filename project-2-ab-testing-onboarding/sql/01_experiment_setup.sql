-- Experiment setup: assign paid_search users to A/B variants

SET search_path TO product_analytics;

-- 1) Create assignments table
CREATE TABLE IF NOT EXISTS ab_assignments (
  user_id        BIGINT PRIMARY KEY,
  experiment_name TEXT NOT NULL,
  variant         TEXT NOT NULL CHECK (variant IN ('control','treatment')),
  assigned_ts     TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Optional index for filtering
CREATE INDEX IF NOT EXISTS idx_ab_assignments_exp_variant
  ON ab_assignments (experiment_name, variant);

-- 2) Insert assignments for paid_search users (only if not already assigned)
-- Deterministic 50/50 split using md5(user_id::text)
INSERT INTO ab_assignments (user_id, experiment_name, variant, assigned_ts)
SELECT
  u.user_id,
  'paid_search_onboarding_v1' AS experiment_name,
  CASE
    WHEN ( ('x' || SUBSTRING(md5(u.user_id::text) FROM 1 FOR 8))::bit(32)::int % 2 ) = 0
      THEN 'control'
    ELSE 'treatment'
  END AS variant,
  NOW() AS assigned_ts
FROM users u
WHERE u.acquisition_channel = 'paid_search'
  AND NOT EXISTS (
    SELECT 1
    FROM ab_assignments a
    WHERE a.user_id = u.user_id
      AND a.experiment_name = 'paid_search_onboarding_v1'
  );