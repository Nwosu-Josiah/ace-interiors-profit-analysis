
-- Goal: Profitability ranking, margin, and drivers by property, state, and property_type.

-- Revenue, Cost, Profit per property

WITH revenue AS (
  SELECT
    property_id,
    SUM(total_amount) AS total_revenue,
    COUNT(*) AS total_bookings,
    AVG(nightly_rate) AS avg_nightly_rate,
    AVG(nights) AS avg_nights
  FROM apartment_bookings
  GROUP BY 1
),
costs AS (
  SELECT
    property_id,
    SUM(amount) AS total_operating_cost
  FROM apartment_operating_costs
  GROUP BY 1
)
SELECT
  r.property_id,
  d.property_type,
  d.state AS property_state,
  r.total_bookings,
  r.avg_nights,
  r.avg_nightly_rate,
  r.total_revenue,
  COALESCE(c.total_operating_cost, 0) AS total_operating_cost,
  r.total_revenue - COALESCE(c.total_operating_cost, 0) AS profit,
  ROUND((r.total_revenue - COALESCE(c.total_operating_cost, 0)) / NULLIF(r.total_revenue, 0), 4) AS profit_margin
FROM revenue r
LEFT JOIN costs c USING(property_id)
LEFT JOIN apartment_descriptions d USING(property_id)
ORDER BY profit DESC;

-- Profitability by state and property type

WITH property_profit AS (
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
    r.total_revenue,
    COALESCE(c.total_operating_cost, 0) AS total_operating_cost,
    r.total_revenue - COALESCE(c.total_operating_cost, 0) AS profit
  FROM revenue r
  LEFT JOIN costs c USING(property_id)
)
SELECT
  d.state AS property_state,
  d.property_type,
  COUNT(DISTINCT p.property_id) AS properties,
  SUM(p.total_revenue) AS revenue,
  SUM(p.total_operating_cost) AS operating_cost,
  SUM(p.profit) AS profit,
  ROUND(SUM(p.profit) / NULLIF(SUM(p.total_revenue), 0), 4) AS profit_margin
FROM property_profit p
LEFT JOIN apartment_descriptions d USING(property_id)
GROUP BY 1,2
ORDER BY profit DESC;