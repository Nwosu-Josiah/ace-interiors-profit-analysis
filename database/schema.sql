CREATE TABLE IF NOT EXISTS stg_apartment_bookings (
  booking_id VARCHAR,
  property_id VARCHAR,
  check_out VARCHAR,
  "check_out.1" VARCHAR,
  days_spent VARCHAR,     
  nightly_rate DOUBLE,
  total_amount DOUBLE
);

CREATE TABLE IF NOT EXISTS stg_apartment_descriptions (
  property_id VARCHAR,
  property_type VARCHAR,
  number_of_rooms INTEGER,
  property_size_sqm DOUBLE,
  state VARCHAR
);

CREATE TABLE IF NOT EXISTS stg_apartment_operating_costs (
  expense_id VARCHAR,
  property_id VARCHAR,
  expense_type VARCHAR,
  expense_date DATE,
  amount DOUBLE
);

CREATE TABLE IF NOT EXISTS stg_renovation_projects (
  project_id VARCHAR,
  project_type VARCHAR,
  location VARCHAR,
  start_date DATE,
  end_date DATE,
  project_duration INTEGER,
  estimated_cost DOUBLE,
  actual_cost DOUBLE,
  gross_revenue DOUBLE,
  project_status VARCHAR
);

CREATE TABLE IF NOT EXISTS stg_occupancy_context (
  booking_id VARCHAR,
  property_id VARCHAR,
  nights INTEGER,
  total_available_days INTEGER,
  occupancy_rate DOUBLE
);

CREATE TABLE IF NOT EXISTS stg_pricing_context (
  booking_id VARCHAR,
  property_id VARCHAR,
  state VARCHAR,
  num_rooms INTEGER,
  nightly_rate DOUBLE,
  season VARCHAR,
  market_avg_price DOUBLE,
  market_avg_price_seasonal DOUBLE,
  pricing_position VARCHAR,
  state_base_market_2room DOUBLE,
  room_multiplier DOUBLE,
  season_multiplier DOUBLE
);

CREATE TABLE IF NOT EXISTS stg_customer_behavior_context (
  booking_id VARCHAR,
  property_id VARCHAR,
  booking_channel VARCHAR,
  guest_type VARCHAR,
  repeat_guest VARCHAR
);

-- =========================
-- NORMALIZED VIEWS (clean names + types)
-- =========================

-- Normalize bookings naming: treat 'check_out' as check_in_date
-- and 'check_out.1' as check_out_date based on observed usage.
CREATE OR REPLACE VIEW apartment_bookings AS
SELECT
  booking_id,
  property_id,
  TRY_STRPTIME(check_out, '%m/%d/%Y')::DATE        AS check_in_date,
  TRY_STRPTIME("check_out.1", '%m/%d/%Y')::DATE    AS check_out_date,
  TRY_CAST(days_spent AS INTEGER)                  AS nights,
  nightly_rate,
  total_amount
FROM stg_apartment_bookings;

CREATE OR REPLACE VIEW apartment_descriptions AS
SELECT
  property_id,
  property_type,
  number_of_rooms AS num_rooms,
  property_size_sqm,
  state
FROM stg_apartment_descriptions;

CREATE OR REPLACE VIEW apartment_operating_costs AS
SELECT
  expense_id,
  property_id,
  expense_type,
  expense_date,
  amount
FROM stg_apartment_operating_costs;

CREATE OR REPLACE VIEW renovation_projects AS
SELECT
  project_id,
  project_type,
  location,
  start_date,
  end_date,
  project_duration,
  estimated_cost,
  actual_cost,
  gross_revenue,
  project_status
FROM stg_renovation_projects;

CREATE OR REPLACE VIEW occupancy_context AS
SELECT
  booking_id,
  property_id,
  nights,
  total_available_days,
  occupancy_rate
FROM stg_occupancy_context;

CREATE OR REPLACE VIEW pricing_context AS
SELECT
  booking_id,
  property_id,
  state,
  num_rooms,
  nightly_rate,
  season,
  market_avg_price,
  market_avg_price_seasonal,
  pricing_position,
  state_base_market_2room,
  room_multiplier,
  season_multiplier
FROM stg_pricing_context;

CREATE OR REPLACE VIEW customer_behavior_context AS
SELECT
  booking_id,
  property_id,
  booking_channel,
  guest_type,
  repeat_guest
FROM stg_customer_behavior_context;

-- =========================
-- MASTER VIEW (one-stop analysis dataset)
-- =========================

CREATE OR REPLACE VIEW master_dataset AS
SELECT
  b.booking_id,
  b.property_id,
  b.check_in_date,
  b.check_out_date,
  b.nights,
  b.nightly_rate,
  b.total_amount,

  d.property_type,
  d.num_rooms,
  d.property_size_sqm,
  d.state AS property_state,

  o.total_available_days,
  o.occupancy_rate,

  p.market_avg_price,
  p.market_avg_price_seasonal,
  p.pricing_position,
  p.season,

  c.booking_channel,
  c.guest_type,
  c.repeat_guest
FROM apartment_bookings b
LEFT JOIN apartment_descriptions d USING(property_id)
LEFT JOIN occupancy_context o USING(booking_id, property_id)
LEFT JOIN pricing_context p USING(booking_id, property_id)
LEFT JOIN customer_behavior_context c USING(booking_id, property_id);
