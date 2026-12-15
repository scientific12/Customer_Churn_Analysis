# ER Diagram

```mermaid
erDiagram
    customers ||--|| services : "has"
    customers ||--|| contracts_billing : "is billed by"
    customers ||--|| churn_labels : "has outcome"

    customers {
        TEXT customer_id PK
        TEXT gender
        INTEGER senior_citizen
        TEXT partner
        TEXT dependents
    }
    services {
        TEXT customer_id PK,FK
        TEXT phone_service
        TEXT multiple_lines
        TEXT internet_service
        TEXT online_security
        TEXT online_backup
        TEXT device_protection
        TEXT tech_support
        TEXT streaming_tv
        TEXT streaming_movies
    }
    contracts_billing {
        TEXT customer_id PK,FK
        INTEGER tenure_months
        TEXT contract
        TEXT paperless_billing
        TEXT payment_method
        REAL monthly_charges
        REAL total_charges
    }
    churn_labels {
        TEXT customer_id PK,FK
        TEXT churn
    }
```

Each customer has exactly one row in each of the other three tables (one-to-one).