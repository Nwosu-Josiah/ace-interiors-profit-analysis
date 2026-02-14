-- Goal: Cost leakage, cost composition, high-cost properties, and cost intensity vs revenue.

-- Cost composition by category (overall) 
SELECT
  expense_type AS cost_category,
  SUM(amount) AS total_cost,
  ROUND(SUM(amount) / NULLIF(SUM(SUM(amount)) OVER(), 0), 4) AS share_of_total
FROM apartment_operating_costs
GROUP BY 1
ORDER BY total_cost DESC;

-- Cost per property (ranking)
SELECT
  property_id,
  SUM(amount) AS total_operating_cost
FROM apartment_operating_costs
GROUP BY 1
ORDER BY total_operating_cost DESC;

-- Cost intensity: cost / revenue per property
WITH revenue AS (
  SELECT property_id, SUM(total_amount) AS total_revenue
  FROM apartment_bookings
  GROUP BY 1
),
costs AS (
  SELECT property_id, SUM(amount) AS total_operating_cost
  FROM apartment_operating_costs
  GROUP BY 1
)
SELECT
  r.property_id,
  d.state AS property_state,
  d.property_type,
  r.total_revenue,
  COALESCE(c.total_operating_cost, 0) AS total_operating_cost,
  ROUND(COALESCE(c.total_operating_cost, 0) / NULLIF(r.total_revenue, 0), 4) AS cost_to_revenue_ratio
FROM revenue r
LEFT JOIN costs c USING(property_id)
LEFT JOIN apartment_descriptions d USING(property_id)
ORDER BY cost_to_revenue_ratio DESC;