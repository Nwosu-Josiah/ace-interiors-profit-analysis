-- Goal: Capacity utilization (occupancy), revenue vs occupancy, identify under-monetized or low-occupancy properties.

-- Occupancy per property (simulated context)

SELECT
  property_id,
  MAX(total_available_days) AS total_available_days,
  MAX(occupancy_rate) AS occupancy_rate
FROM occupancy_context
GROUP BY 1
ORDER BY occupancy_rate DESC;

-- Revenue + Profit vs Occupancy (key chart)

WITH revenue AS (
  SELECT property_id, SUM(total_amount) AS total_revenue
  FROM apartment_bookings
  GROUP BY 1
),
costs AS (
  SELECT property_id, SUM(amount) AS total_operating_cost
  FROM apartment_operating_costs
  GROUP BY 1
),
occ AS (
  SELECT property_id, MAX(occupancy_rate) AS occupancy_rate
  FROM occupancy_context
  GROUP BY 1
)
SELECT
  r.property_id,
  d.property_type,
  d.state AS property_state,
  o.occupancy_rate,
  r.total_revenue,
  COALESCE(c.total_operating_cost, 0) AS total_operating_cost,
  r.total_revenue - COALESCE(c.total_operating_cost, 0) AS profit,
  ROUND((r.total_revenue - COALESCE(c.total_operating_cost, 0)) / NULLIF(r.total_revenue, 0), 4) AS profit_margin
FROM revenue r
LEFT JOIN costs c USING(property_id)
LEFT JOIN occ o USING(property_id)
LEFT JOIN apartment_descriptions d USING(property_id)
ORDER BY o.occupancy_rate DESC, profit DESC;

-- Identify low occupancy properties (threshold-based)

WITH occ AS (
  SELECT property_id, MAX(occupancy_rate) AS occupancy_rate
  FROM occupancy_context
  GROUP BY 1
)
SELECT
  o.property_id,
  d.state,
  d.property_type,
  o.occupancy_rate
FROM occ o
LEFT JOIN apartment_descriptions d USING(property_id)
WHERE o.occupancy_rate < 0.50
ORDER BY o.occupancy_rate ASC;
