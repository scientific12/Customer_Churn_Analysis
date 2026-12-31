# Customer Churn Analysis & Prediction

A 6-month data science internship project. I use SQL and Python to find out why customers leave a telecom company, build a model that predicts who may leave next, and turn the results into recommendations the business can act on.

Author: Samiksha Shinde

Mentor: Chandani mam

Duration: 10 Dec 2026 to 9 Jun 2027 (26 weeks, 4 hours per day)

---

## 1. Problem

A telecom company is losing customers. About 1 in 4 customers has left (churned). Keeping a customer costs much less than winning a new one, so the company wants to know who is likely to leave before it happens.

## 2. Goals

1. Understand: find which customers churn and why, using SQL and exploratory analysis.
2. Predict: estimate each customer's probability of churning with machine-learning models, and justify the final model.
3. Act: save predictions in the database, list the highest-risk and highest-revenue customers, and recommend retention actions.
4. Communicate: present the findings to a non-technical audience in a short report and slide deck.
5. Engineer: deliver clean, documented, reproducible code.

## 3. Data

| Item | Details |
|---|---|
| Source | Synthetic practice data that imitates the structure of the public IBM/Telco Customer Churn dataset |
| Size | 7,043 customers |
| Churn share | About 26% (the data is imbalanced) |
| Format | SQLite database: `data/raw/churn.db` |
| Target column | `churn` (`Yes` = left, `No` = stayed; `1` and `0` in the view) |

Tables

| Table | What it holds |
|---|---|
| `customers` | Who the customer is: gender, senior citizen, partner, dependents |
| `services` | What they subscribe to: phone, internet, security, tech support, streaming |
| `contracts_billing` | How they are billed: tenure, contract, payment method, monthly and total charges |
| `churn_labels` | What happened: churn (Yes or No) |
| `customer_features` (view) | All tables joined, with churn as 0 or 1 |

Known data issue: a few new customers have an empty `total_charges`. This is intentional. How I handle it is recorded in `DECISIONS.md`.

See `docs/data_dictionary.md` for every column and `docs/er_diagram.md` for the table relationships.

## 4. Tools

- Python 3 (pandas, numpy, matplotlib, seaborn, scikit-learn, xgboost, shap, imbalanced-learn, pytest, streamlit)
- SQL (SQLite)
- Jupyter Notebook / JupyterLab
- Git and GitHub, VS Code

## 5. Project structure

```
Customer_Churn_Analysis/
├── app/            Streamlit dashboard
├── data/           raw/churn.db (the database, created by a script)
├── docs/           problem statement, data dictionary, ER diagram
├── models/         saved trained models
├── notebooks/      cleaning, EDA, modeling, interpretation
├── reports/        final report and slide deck
├── scripts/        helper scripts (database generation and checks)
├── sql/            schema, exploration, advanced queries, feature view
├── src/            reusable Python code (data, features, train, predict)
├── tests/          pytest tests
├── DECISIONS.md    why I chose each method, cleaning rule and threshold
├── PROGRESS.md     daily progress log
├── requirements.txt
└── README.md
```

## 6. How to run

1. Clone the repository

```
git clone https://github.com/scientific12/Customer_Churn_Analysis.git
cd Customer_Churn_Analysis
```

2. Create and activate a virtual environment (Windows)

```
python -m venv venv
venv\Scripts\activate
```

3. Install the libraries

```
python -m pip install -r requirements.txt
```

4. Create the database

```
python scripts/02_generate_db.py
```

5. Test the database connection

```python
import sqlite3
import pandas as pd

con = sqlite3.connect("data/raw/churn.db")
df = pd.read_sql("SELECT * FROM customer_features", con)
print(df.shape, df.churn.mean())
```

Expected output: `(7043, 21)` and a churn rate of about `0.26`.

## 7. Work plan and status

| Weeks | Phase | Output | Status |
|---|---|---|---|
| 1 | Setup and understanding | Repo, README, problem statement | Done |
| 2 | Database build | `sql/01_schema.sql`, `scripts/02_generate_db.py` | Done |
| 3 | SQL exploration | `sql/03_exploration.sql` | Done |
| 4 | Advanced SQL | `sql/04_advanced.sql` | In progress |
| 5 | SQL features | `sql/05_features_view.sql` | Not started |
| 6 | SQL quality and performance | `sql/06_quality_checks.sql`, ER diagram | Not started |
| 7 | Python cleaning | Notebook 01 | Not started |
| 8-9 | EDA, statistics and insights | Notebooks 02 and 02b | Not started |
| 10-15 | Modeling and evaluation | Notebooks 03 and 04, model comparison, tuning log | Not started |
| 16 | Model interpretation | Notebook 05 (SHAP) | Not started |
| 17 | Write-back and revenue at risk | `sql/07_top_risk.sql`, predictions table | Not started |
| 18-20 | Productionize | `src/`, tests, Streamlit dashboard | Not started |
| 21-24 | Second project (Olist) | RFM analysis and K-Means segmentation | Not started |
| 25-26 | Reporting and hand-over | Final report, deck, README | Not started |

## Progress

- [x] Week 1: repository, folder structure, environment
- [x] Week 1: problem statement and README (draft)
- [x] Week 2: database build (schema, keys, indexes, load script)
- [x] Week 2: SQL practice and 17 business queries
- [x] Week 3: SQL exploration (joins, CASE, subqueries, constraints)
- [ ] Week 4: advanced SQL (31 Dec to 6 Jan)

## Status: Week 3 of 26 completed (SQL exploration)

## Next

Week 4: CTEs, window functions, views, indexes, triggers and stored procedures.

## 8. Key results

To be filled in as the project progresses.

- Overall churn rate: 26.0% (1,834 of 7,043 customers)
- Contract: month-to-month 43.4%, one year 8.5%, two year 1.6%
- Tenure: 52.3% in the first 12 months, 4.4% after 48 months
- Internet service: fiber optic 38.1%, DSL 22.1%, no internet 5.9%
- Payment method: electronic check is highest at 42.3%
- Highest-risk group: month-to-month with fiber optic, 62.5%
- Average monthly charge: 76.8 for churned customers, 59.7 for those who stayed
- Final model and its recall, precision and PR-AUC: to be added after modeling
- Revenue at risk and expected saving from retention actions: to be added after modeling

These are patterns in synthetic data and do not prove cause.

## 9. Notes

- Models are judged by recall and PR-AUC, not accuracy. A model that always says "No" would be about 74% accurate and useless.
- Data is split into train and test sets before any preprocessing that learns from it, to avoid leakage.
- File paths are relative and no passwords are stored in the code.