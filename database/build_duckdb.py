import duckdb

DB_PATH = "database/ace_interiors.duckdb"
con = duckdb.connect(DB_PATH)

con.execute(open("database/schema.sql", "r", encoding="utf-8").read())

con.execute("INSERT INTO stg_apartment_bookings SELECT * FROM read_csv_auto('data/cleaned_data/apartment_bookings_clean_v1.csv');")
con.execute("INSERT INTO stg_apartment_descriptions SELECT * FROM read_csv_auto('data/cleaned_data/apartment_descriptions_clean_v1.csv');")
con.execute("INSERT INTO stg_apartment_operating_costs SELECT * FROM read_csv_auto('data/cleaned_data/apartment_operating_costs_clean_v1.csv');")
con.execute("INSERT INTO stg_renovation_projects SELECT * FROM read_csv_auto('data/cleaned_data/renovation_projects_clean_v1.csv');")

con.execute("INSERT INTO stg_occupancy_context SELECT * FROM read_csv_auto('data/enrichments/occupancy_context.csv');")
con.execute("INSERT INTO stg_pricing_context SELECT * FROM read_csv_auto('data/enrichments/pricing_context.csv');")
con.execute("INSERT INTO stg_customer_behavior_context SELECT * FROM read_csv_auto('data/enrichments/customer_behavior_context.csv');")

print(f"Built database: {DB_PATH}")