-- Goal: Market comparison, underpricing detection, seasonality performance, pricing-position performance.

-- Booking counts & average pricing position by state

SELECT
  property_state,
  pricing_position,
  COUNT(*) AS bookings,
  AVG(nightly_rate) AS avg_rate,
  AVG(market_avg_price) AS avg_market
FROM master_dataset
GROUP BY 1,2
ORDER BY property_state, pricing_position;

-- Underpriced bookings: gap vs market (top opportunities)

SELECT
  booking_id,
  property_id,
  property_state,
  season,
  nightly_rate,
  market_avg_price,
  (market_avg_price - nightly_rate) AS price_gap
FROM master_dataset
WHERE pricing_position = 'Underpriced'
ORDER BY price_gap DESC
LIMIT 50;

-- Seasonal performance: Peak vs Off-Peak

SELECT
  season,
  COUNT(*) AS bookings,
  SUM(total_amount) AS revenue,
  AVG(nightly_rate) AS avg_rate,
  AVG(nights) AS avg_nights
FROM master_dataset
GROUP BY 1
ORDER BY revenue DESC;

-- Pricing position performance: does premium still sell?

SELECT
  pricing_position,
  COUNT(*) AS bookings,
  SUM(total_amount) AS revenue,
  AVG(nightly_rate) AS avg_rate,
  AVG(nights) AS avg_nights
FROM master_dataset
GROUP BY 1
ORDER BY revenue DESC;