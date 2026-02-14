-- Goal: executive-ready answers: what to do, where to act, and expected impact levers.

-- 1) Which properties should we prioritize for price increases?
-- Criteria: High occupancy + Underpriced (market gap)

WITH occ AS (
  SELECT property_id, MAX(occupancy_rate) AS occupancy_rate
  FROM occupancy_context
  GROUP BY 1
),
gaps AS (
  SELECT
    property_id,
    AVG(market_avg_price - nightly_rate) AS avg_price_gap,
    COUNT(*) AS underpriced_bookings
  FROM master_dataset
  WHERE pricing_position = 'Underpriced'
  GROUP BY 1
),
profit AS (
  WITH revenue AS (
    SELECT property_id, SUM(total_amount) AS total_revenue
    FROM apartment_bookings GROUP BY 1
  ),
  costs AS (
    SELECT property_id, SUM(amount) AS total_operating_cost
    FROM apartment_operating_costs GROUP BY 1
  )
  SELECT
    r.property_id,
    r.total_revenue,
    COALESCE(c.total_operating_cost, 0) AS total_operating_cost,
    r.total_revenue - COALESCE(c.total_operating_cost, 0) AS profit
  FROM revenue r
  LEFT JOIN costs c USING(property_id)
)
SELECT
  p.property_id,
  d.state AS property_state,
  d.property_type,
  o.occupancy_rate,
  g.avg_price_gap,
  g.underpriced_bookings,
  p.total_revenue,
  p.profit
FROM profit p
LEFT JOIN occ o USING(property_id)
LEFT JOIN gaps g USING(property_id)
LEFT JOIN apartment_descriptions d USING(property_id)
WHERE o.occupancy_rate >= 0.60
  AND g.avg_price_gap IS NOT NULL
ORDER BY g.avg_price_gap DESC, p.profit DESC
LIMIT 15;

-- 2) Which properties are “fix or drop” candidates?
-- Criteria: Low occupancy + low/negative profit OR high costs
WITH profit AS (
  WITH revenue AS (
    SELECT property_id, SUM(total_amount) AS total_revenue
    FROM apartment_bookings GROUP BY 1
  ),
  costs AS (
    SELECT property_id, SUM(amount) AS total_operating_cost
    FROM apartment_operating_costs GROUP BY 1
  )
  SELECT
    r.property_id,
    r.total_revenue,
    COALESCE(c.total_operating_cost, 0) AS total_operating_cost,
    r.total_revenue - COALESCE(c.total_operating_cost, 0) AS profit
  FROM revenue r
  LEFT JOIN costs c USING(property_id)
),
occ AS (
  SELECT property_id, MAX(occupancy_rate) AS occupancy_rate
  FROM occupancy_context
  GROUP BY 1
)
SELECT
  p.property_id,
  d.state AS property_state,
  d.property_type,
  o.occupancy_rate,
  p.total_revenue,
  p.total_operating_cost,
  p.profit
FROM profit p
LEFT JOIN occ o USING(property_id)
LEFT JOIN apartment_descriptions d USING(property_id)
WHERE (o.occupancy_rate < 0.45 AND p.profit <= 0)
   OR (p.total_operating_cost / NULLIF(p.total_revenue, 0)) > 0.75
ORDER BY o.occupancy_rate ASC, p.profit ASC
LIMIT 20;

-- 3) What cost categories should leadership control first?
-- Show top cost categories and their share.

SELECT
  expense_type AS cost_category,
  SUM(amount) AS total_cost,
  ROUND(SUM(amount) / NULLIF(SUM(SUM(amount)) OVER(), 0), 4) AS share_of_total
FROM apartment_operating_costs
GROUP BY 1
ORDER BY total_cost DESC
LIMIT 10;

-- 4) Which renovation types are worth scaling?
-- Criteria: high ROI + low overrun

WITH summary AS (
  SELECT
    project_type,
    location,
    COUNT(*) AS projects,
    AVG((gross_revenue - actual_cost) / NULLIF(actual_cost, 0)) AS avg_roi,
    AVG((actual_cost - estimated_cost) / NULLIF(estimated_cost, 0)) AS avg_overrun_pct
  FROM renovation_projects
  GROUP BY 1,2
)
SELECT *
FROM summary
WHERE projects >= 5
ORDER BY avg_roi DESC, avg_overrun_pct ASC
LIMIT 15;
