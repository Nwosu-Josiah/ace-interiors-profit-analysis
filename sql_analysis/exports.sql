-- 1) Property Profitability (Revenue - Cost)
 
COPY (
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
) TO 'outputs/kpis/property_profitability.csv' (HEADER, DELIMITER ',');

 
-- 2) Profitability by State & Property Type
 
COPY (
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
  profit AS (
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
  FROM profit p
  LEFT JOIN apartment_descriptions d USING(property_id)
  GROUP BY 1,2
) TO 'outputs/kpis/profit_by_state_property_type.csv' (HEADER, DELIMITER ',');

 
-- 3) Occupancy + Profit Matrix (Key scatter)
 
COPY (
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
    d.state AS property_state,
    d.property_type,
    o.occupancy_rate,
    r.total_revenue,
    COALESCE(c.total_operating_cost, 0) AS total_operating_cost,
    r.total_revenue - COALESCE(c.total_operating_cost, 0) AS profit,
    ROUND((r.total_revenue - COALESCE(c.total_operating_cost, 0)) / NULLIF(r.total_revenue, 0), 4) AS profit_margin
  FROM revenue r
  LEFT JOIN costs c USING(property_id)
  LEFT JOIN occ o USING(property_id)
  LEFT JOIN apartment_descriptions d USING(property_id)
) TO 'outputs/kpis/occupancy_profit_matrix.csv' (HEADER, DELIMITER ',');

 
-- 4) Low Occupancy Properties (Threshold list)
 
COPY (
  WITH occ AS (
    SELECT property_id, MAX(occupancy_rate) AS occupancy_rate
    FROM occupancy_context
    GROUP BY 1
  )
  SELECT
    o.property_id,
    d.state AS property_state,
    d.property_type,
    o.occupancy_rate
  FROM occ o
  LEFT JOIN apartment_descriptions d USING(property_id)
  WHERE o.occupancy_rate < 0.50
) TO 'outputs/kpis/low_occupancy_properties.csv' (HEADER, DELIMITER ',');

 
-- 5) Pricing by State / Position / Season
 
COPY (
  SELECT
    property_state,
    pricing_position,
    season,
    COUNT(*) AS bookings,
    SUM(total_amount) AS revenue,
    AVG(nightly_rate) AS avg_rate,
    AVG(market_avg_price) AS avg_market
  FROM master_dataset
  GROUP BY 1,2,3
) TO 'outputs/kpis/pricing_by_state_position_season.csv' (HEADER, DELIMITER ',');

 
-- 6) Underpriced Opportunities (Top gaps)
 
COPY (
  SELECT
    booking_id,
    property_id,
    property_state,
    season,
    nightly_rate,
    market_avg_price,
    (market_avg_price - nightly_rate) AS price_gap,
    total_amount
  FROM master_dataset
  WHERE pricing_position = 'Underpriced'
  ORDER BY price_gap DESC
  LIMIT 200
) TO 'outputs/kpis/underpriced_opportunities.csv' (HEADER, DELIMITER ',');

 
-- 7) Seasonality Summary (Peak vs Off-Peak)
 
COPY (
  SELECT
    season,
    COUNT(*) AS bookings,
    SUM(total_amount) AS revenue,
    AVG(nightly_rate) AS avg_rate,
    AVG(nights) AS avg_nights
  FROM master_dataset
  GROUP BY 1
) TO 'outputs/kpis/seasonality_summary.csv' (HEADER, DELIMITER ',');

 
-- 8) Cost Composition (Category share)
 
COPY (
  SELECT
    expense_type AS cost_category,
    SUM(amount) AS total_cost,
    ROUND(SUM(amount) / NULLIF(SUM(SUM(amount)) OVER(), 0), 4) AS share_of_total
  FROM apartment_operating_costs
  GROUP BY 1
  ORDER BY total_cost DESC
) TO 'outputs/kpis/cost_composition.csv' (HEADER, DELIMITER ',');

 
-- 9) Cost Intensity by Property (Cost/Revenue)
 
COPY (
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
) TO 'outputs/kpis/cost_intensity_by_property.csv' (HEADER, DELIMITER ',');

 
-- 10) Renovation ROI + Overrun Summary
 
COPY (
  SELECT
    project_type,
    location,
    project_status,
    COUNT(*) AS projects,
    AVG(actual_cost) AS avg_actual_cost,
    AVG(gross_revenue) AS avg_gross_revenue,
    AVG((gross_revenue - actual_cost) / NULLIF(actual_cost, 0)) AS avg_roi,
    AVG((actual_cost - estimated_cost) / NULLIF(estimated_cost, 0)) AS avg_overrun_pct
  FROM renovation_projects
  GROUP BY 1,2,3
) TO 'outputs/kpis/renovation_roi_overrun_summary.csv' (HEADER, DELIMITER ',');

 
-- 11) Worst Renovation Overruns (Top 50)
 
COPY (
  SELECT
    project_id,
    project_type,
    location,
    estimated_cost,
    actual_cost,
    (actual_cost - estimated_cost) AS overrun_amount,
    ROUND((actual_cost - estimated_cost) / NULLIF(estimated_cost, 0), 4) AS overrun_pct,
    gross_revenue,
    ROUND((gross_revenue - actual_cost) / NULLIF(actual_cost, 0), 4) AS roi,
    project_status
  FROM renovation_projects
  ORDER BY overrun_pct DESC
  LIMIT 50
) TO 'outputs/kpis/worst_renovation_overruns.csv' (HEADER, DELIMITER ',');

 
-- 12) Executive Action List (Where to act)
-- High occupancy + underpriced + profit context
 
COPY (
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
      r.total_revenue - COALESCE(c.total_operating_cost, 0) AS profit,
      ROUND((r.total_revenue - COALESCE(c.total_operating_cost, 0)) / NULLIF(r.total_revenue, 0), 4) AS profit_margin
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
    p.profit,
    p.profit_margin
  FROM profit p
  LEFT JOIN occ o USING(property_id)
  LEFT JOIN gaps g USING(property_id)
  LEFT JOIN apartment_descriptions d USING(property_id)
  WHERE o.occupancy_rate >= 0.60
    AND g.avg_price_gap IS NOT NULL
  ORDER BY g.avg_price_gap DESC, p.profit DESC
  LIMIT 25
) TO 'outputs/kpis/executive_action_list.csv' (HEADER, DELIMITER ',');
