-- Goal: Renovation ROI, cost overruns, payback proxy, and performance by type/location/status.
 
-- Cost overruns (absolute + percentage)
SELECT
  project_type,
  location,
  project_status,
  COUNT(*) AS projects,
  AVG(actual_cost - estimated_cost) AS avg_overrun,
  AVG((actual_cost - estimated_cost) / NULLIF(estimated_cost, 0)) AS avg_overrun_pct
FROM renovation_projects
GROUP BY 1,2,3
ORDER BY avg_overrun_pct DESC;

-- ROI by type/location
SELECT
  project_type,
  location,
  COUNT(*) AS projects,
  AVG(actual_cost) AS avg_actual_cost,
  AVG(gross_revenue) AS avg_gross_revenue,
  AVG((gross_revenue - actual_cost) / NULLIF(actual_cost, 0)) AS avg_roi
FROM renovation_projects
GROUP BY 1,2
ORDER BY avg_roi DESC;

-- Worst overruns (top 25)
SELECT
  project_id,
  project_type,
  location,
  estimated_cost,
  actual_cost,
  (actual_cost - estimated_cost) AS overrun_amount,
  ROUND((actual_cost - estimated_cost) / NULLIF(estimated_cost, 0), 4) AS overrun_pct,
  gross_revenue,
  ROUND((gross_revenue - actual_cost) / NULLIF(actual_cost, 0), 4) AS roi
FROM renovation_projects
ORDER BY overrun_pct DESC
LIMIT 25;