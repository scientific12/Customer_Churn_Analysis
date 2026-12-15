-- Customer Churn project: normalized schema (SQLite)
PRAGMA foreign_keys = ON;

DROP VIEW  IF EXISTS customer_features;
DROP TABLE IF EXISTS churn_labels;
DROP TABLE IF EXISTS contracts_billing;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id    TEXT PRIMARY KEY,
    gender         TEXT NOT NULL CHECK (gender IN ('Male','Female')),
    senior_citizen INTEGER NOT NULL CHECK (senior_citizen IN (0,1)),
    partner        TEXT NOT NULL CHECK (partner IN ('Yes','No')),
    dependents     TEXT NOT NULL CHECK (dependents IN ('Yes','No'))
);

CREATE TABLE services (
    customer_id       TEXT PRIMARY KEY REFERENCES customers(customer_id),
    phone_service     TEXT NOT NULL CHECK (phone_service IN ('Yes','No')),
    multiple_lines    TEXT NOT NULL CHECK (multiple_lines IN ('Yes','No','No phone service')),
    internet_service  TEXT NOT NULL CHECK (internet_service IN ('DSL','Fiber optic','No')),
    online_security   TEXT NOT NULL CHECK (online_security IN ('Yes','No','No internet service')),
    online_backup     TEXT NOT NULL CHECK (online_backup IN ('Yes','No','No internet service')),
    device_protection TEXT NOT NULL CHECK (device_protection IN ('Yes','No','No internet service')),
    tech_support      TEXT NOT NULL CHECK (tech_support IN ('Yes','No','No internet service')),
    streaming_tv      TEXT NOT NULL CHECK (streaming_tv IN ('Yes','No','No internet service')),
    streaming_movies  TEXT NOT NULL CHECK (streaming_movies IN ('Yes','No','No internet service'))
);

CREATE TABLE contracts_billing (
    customer_id       TEXT PRIMARY KEY REFERENCES customers(customer_id),
    tenure_months     INTEGER NOT NULL CHECK (tenure_months >= 0),
    contract          TEXT NOT NULL CHECK (contract IN ('Month-to-month','One year','Two year')),
    paperless_billing TEXT NOT NULL CHECK (paperless_billing IN ('Yes','No')),
    payment_method    TEXT NOT NULL CHECK (payment_method IN
        ('Electronic check','Mailed check','Bank transfer (automatic)','Credit card (automatic)')),
    monthly_charges   REAL NOT NULL CHECK (monthly_charges >= 0),
    total_charges     REAL            -- NULL for brand-new customers (tenure = 0), as in the real Telco data
);

CREATE TABLE churn_labels (
    customer_id TEXT PRIMARY KEY REFERENCES customers(customer_id),
    churn       TEXT NOT NULL CHECK (churn IN ('Yes','No'))
);

CREATE INDEX idx_billing_contract ON contracts_billing(contract);
CREATE INDEX idx_billing_payment  ON contracts_billing(payment_method);
CREATE INDEX idx_billing_tenure   ON contracts_billing(tenure_months);
CREATE INDEX idx_services_internet ON services(internet_service);
CREATE INDEX idx_churn_label      ON churn_labels(churn);

-- Handy flat view for Python (pd.read_sql) and for Week 5 feature engineering
CREATE VIEW customer_features AS
SELECT c.customer_id, c.gender, c.senior_citizen, c.partner, c.dependents,
       s.phone_service, s.multiple_lines, s.internet_service, s.online_security,
       s.online_backup, s.device_protection, s.tech_support, s.streaming_tv, s.streaming_movies,
       b.tenure_months, b.contract, b.paperless_billing, b.payment_method,
       b.monthly_charges, b.total_charges,
       CASE WHEN l.churn = 'Yes' THEN 1 ELSE 0 END AS churn
FROM customers c
JOIN services s          ON s.customer_id = c.customer_id
JOIN contracts_billing b ON b.customer_id = c.customer_id
JOIN churn_labels l      ON l.customer_id = c.customer_id;
