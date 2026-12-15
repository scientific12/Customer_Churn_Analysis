import sqlite3
import pandas as pd

con = sqlite3.connect("data/raw/churn.db")
df = pd.read_sql("SELECT * FROM customer_features", con)
print(df.shape, df.churn.mean())
con.close()