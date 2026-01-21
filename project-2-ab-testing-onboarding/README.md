<h2>📊  A/B Test: Onboarding Optimization for Paid Search Users</h2>

<h3> 🔍 Overview </h3>

This project designs and analyzes an A/B test aimed at improving early engagement for users acquired via **paid_search**, based on prior findings that this channel underperforms in retention and monetization.

---

<h3> 📁 Project structure</h3>

project-2-ab-testing-onboarding/
<ul>
  - sql/<br>
  <ul>
    01_experiment_setup.sql<br>
    02_sanity_checks.sql<br>
    03_primary_metric_d7_retention.sql<br>
    04_secondary_metric_payment_conversion.sql<br>
  </ul>
  - notebooks/<br>
  <ul>
    01_ab_test_analysis.ipynb
  </ul>
  - README.md<br>
</ul>

<h3>⚠️ Hypothesis</h3>

If we simplify onboarding for paid search users, 
**D7 retention** and **conversion to payment** will increase due to faster activation and clearer value delivery.

<h3> Experiment design</h3>

- Target segment: `acquisition_channel = 'paid_search'`
- Variants:
  - Control: existing onboarding
  - Treatment: simplified onboarding
- Randomization: user-level 50/50 split (deterministic assignment for reproducibility)
- Primary metric: D7 retention (`session_start` on day 7 after signup)
- Secondary metrics: conversion to payment (≤30 days), ARPU/LTV (optional)

<h3> Data model</h3>

- `users`, `events`, `payments`
- `ab_assignments` table stores experimental assignment (`control` vs `treatment`)

<h3>📊 Analysis</h3>

- SQL: cohort-based metric computation by variant
- Python: confidence intervals, z-test for difference in proportions, and visualizations

<h3>⭐ Results</h3>

**The experiment did not show a statistically significant impact on the primary metric.**

- D7 retention:
  - Control: 31.33%
  - Treatment: 31.22%
- Absolute difference: −0.11 pp
- p-value: 0.96
- 95% CI: [−4.5 pp ; +4.3 pp]

The confidence interval includes zero and the observed effect size is negligible, 
indicating no measurable improvement from the onboarding change.

<h3>📘 Recommendations </h3>

- Keep current onboarding
- Revisit hypothesis
- Explore alternative levers