1. Occupancy Context Assumptions
Problem

The dataset contained booking transactions but did not include:

Property availability calendar

Vacant days

True occupancy capacity

This prevented accurate occupancy analysis.

Approach

Each property was assumed to be available year-round.

Total available days per property = 365
Occupancy rate = Total booked nights / 365

Rationale

Shortlet apartments typically operate continuously unless under maintenance.
This assumption enables comparison of:

Underutilized units

High-performing properties

Revenue vs utilization tradeoffs

This assumption is clearly documented for transparency.

2. Market Pricing Simulation (State + Room Based)
Problem

The dataset contained nightly rates but lacked:

Competitor pricing

Market benchmarks

Seasonal pricing context

Without this, pricing efficiency analysis was impossible.

Approach

Market average price was simulated using:

Market price = Base state price (2-room benchmark) × room multiplier

State base benchmark (2-room equivalent)
State	Base Market Price
Lagos	Premium urban market
Abuja	High business demand
Rivers	Mid-tier urban
Oyo	Lower mid-tier
Delta/Enugu	Emerging markets
Room multiplier
Rooms	Multiplier
1 room	0.85
2 rooms	1.00
3 rooms	1.15
4 rooms	1.30
5+ rooms	1.45

This reflects real-world pricing behavior:

Larger apartments command higher nightly rates

Premium states have higher baseline demand

3. Seasonal Demand Adjustment

A seasonal multiplier was introduced:

Season	Multiplier
Peak	1.15
Off-Peak	0.95

Peak periods represent:

Holidays

Conferences

Travel spikes

This allows analysis of:

Peak pricing opportunities

Revenue optimization strategies

Both seasonal and non-seasonal market prices are provided to maintain analytical flexibility.

4. Customer Behavior Simulation

Customer-level attributes were not available.

To enable segmentation analysis, the following were simulated:

Booking Channel

Airbnb

Booking.com

Direct

Agent

Reflects typical shortlet distribution mix.

Guest Type

Business

Leisure

Couple

Family

Enables profitability and retention analysis.

Repeat Guest Flag

Simulated to approximate realistic repeat behavior.

5. Data Integrity Controls

To maintain analytical reliability:

All simulated datasets use real property IDs

All records align with existing bookings

No synthetic properties were introduced

Referential integrity maintained across all tables

This ensures compatibility with SQL joins, dashboards, and financial analysis.

6. Limitations

The following were not available and therefore simulated:

Competitor pricing feeds

True occupancy calendar

Customer CRM history

Maintenance downtime

These limitations are documented to maintain transparency and analytical integrity.