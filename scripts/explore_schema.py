import sqlite3
from pathlib import Path

DB_PATH = Path("data/raw/churn.db")
con = sqlite3.connect(DB_PATH)
cur = con.cursor()

tables = ["customers", "services", "contracts_billing", "churn_labels"]

for t in tables:
    print(f"\n=== {t} ===")
    print("columns (cid, name, type, notnull, default, is_pk):")
    for col in cur.execute(f"PRAGMA table_info({t})"):
        print("  ", col)
    fks = cur.execute(f"PRAGMA foreign_key_list({t})").fetchall()
    print("foreign keys:", fks if fks else "none")

print("\n=== indexes (created by us) ===")
rows = cur.execute(
    "SELECT name, tbl_name FROM sqlite_master "
    "WHERE type='index' AND name NOT LIKE 'sqlite_%' ORDER BY tbl_name, name"
)
for row in rows:
    print("  ", row)

print("\n=== values in key category columns ===")
checks = [
    ("contracts_billing", "contract"),
    ("contracts_billing", "payment_method"),
    ("services", "internet_service"),
    ("churn_labels", "churn"),
]
for t, c in checks:
    q = f"SELECT {c}, COUNT(*) FROM {t} GROUP BY {c} ORDER BY COUNT(*) DESC"
    print(f"{t}.{c}:", cur.execute(q).fetchall())

con.close()