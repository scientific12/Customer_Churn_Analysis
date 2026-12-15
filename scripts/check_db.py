import sqlite3
from pathlib import Path

DB_PATH = Path("data/raw/churn.db")

if not DB_PATH.exists():
    raise SystemExit(f"Database not found at {DB_PATH.resolve()}")

con = sqlite3.connect(DB_PATH)
cur = con.cursor()

for table in ["customers", "services", "contracts_billing", "churn_labels"]:
    n = cur.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    print(f"{table}: {n} rows")

n_view = cur.execute("SELECT COUNT(*) FROM customer_features").fetchone()[0]
print(f"customer_features (view): {n_view} rows")

rate = cur.execute("SELECT ROUND(AVG(churn) * 100, 2) FROM customer_features").fetchone()[0]
print(f"Overall churn rate: {rate}%")

nulls = cur.execute(
    "SELECT COUNT(*) FROM contracts_billing WHERE total_charges IS NULL"
).fetchone()[0]
print(f"Rows with NULL total_charges: {nulls}")

con.close()