<h2> 📊 Product Analytics: Retention & LTV Analysis </h2>

<h3> 🔍 Project overview </h3>

Product analytics project focused on user retention, funnel performance, and monetization for a subscription-based fintech application.
The goal was to identify high-quality acquisition channels and translate analytical findings into actionable product recommendations.

---

<h3> 📁 Project structure</h3>

project-1-retention-monetization/
<ul>
  - data-generation/<br>
  <ul>
    generate_data.ipynb<br>
  </ul>
  - sql/<br>
  <ul>
    project_1_retention_ltv.sql<br>
  </ul>
  - notebooks/<br>
  <ul>
    analytics_visualisations.ipynb
  </ul>
  - README.md<br>
</ul>

<h3> 🗂️ Data</h3>
Event-level data was synthetically generated to closely resemble a real production analytics environment, 
including realistic user behavior, retention patterns, and monetization dynamics.

- ~8,000 users
- ~100,000 events
- ~1,700 payments

Tables: users, events, payments

<h3> 📐 Metrics</h3>

Cohort-based retention (D1 / D7 / D30)

Signup → onboarding → activity → payment funnel

Conversion to payment

ARPU and 30-day LTV

<h3> 🛠️ Tech stack</h3>

SQL: PostgreSQL (CTEs, cohort analysis)

Python: pandas, matplotlib

Tools: Jupyter Notebook, DBeaver

<h3>🔑 Key findings</h3>

- Retention drops sharply within the first 3–5 days after signup, indicating onboarding as the primary churn driver. Partner-acquired users consistently outperform other channels across the entire retention horizon, while paid search users underperform.

- *Partner* users show the strongest retention but underperform in monetization, indicating a potential pricing or value perception gap.

- *Paid search* users underperform in retention and engagement.

- *Paid social* users generate the highest 30-day LTV despite lower volume, suggesting high-value but niche audience segments.

- *Organic* Organic remains the most balanced channel, combining strong monetization with high volume, making it the core growth driver.

- High retention does not always imply high revenue

---

<h3> 💡 Recommendations</h3>

1. Improve onboarding for paid search traffic

2. Test pricing and paywall strategy for partner users

3. Carefully scale paid social while monitoring CAC

4. Continue investing in organic as the core growth channel

