# Decisions Log

1. **Synthetic data:** The dataset comes from `scripts/02_generate_db.py` and is synthetic practice data, not real company data.
2. **churn.db is not committed:** Regenerating it with the script gives identical data, so it is in `.gitignore`.
3. **Python 3.12, SQLite.** Libraries are listed in `requirements.txt`.
4. **Paths:** The generator uses relative paths (`scripts/` -> `../sql`, `../data/raw`).