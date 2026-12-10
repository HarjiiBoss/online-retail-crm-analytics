# Security Notes

# Data Classification

| Dataset | Classification | Notes |
|----------|----------------|-------|
| UCI Online Retail II (`online_retail_II.xlsx`) | Public | Published under CC BY 4.0. Customers appear only as a numeric Customer ID and a country; according to the documentation there are no names, contact details or payment data |

---

# Sensitive Information Review

- [x] No passwords committed
- [x] No API keys committed
- [x] No database credentials committed
- [x] No access tokens committed
- [x] No confidential client data committed
- [x] Personally identifiable information (PII) reviewed: customers appear only as a numeric ID and a country; no description contains an "@", a web address or seven or more digits in a row (`notebooks/02_cleaning_eda.ipynb`, 4 December 2026)
- [x] Dataset anonymized where required: not required; customers are identified only by a number in the published data

---

# Environment Configuration

- [x] `.env` file created (if required): not required, the project reads no settings
- [x] `.env` included in `.gitignore`
- [x] Secrets loaded securely: not applicable, the project uses no credentials
- [x] Local environment tested

---

# Repository Security

- [x] `.gitignore` verified: raw and processed data, `.env`, and DuckDB database files (`*.duckdb`, `*.duckdb.wal`) are ignored
- [x] Raw data excluded where appropriate: the Excel file is linked into `data/raw/` and ignored; only `SOURCE.txt` and `SHA256SUMS.txt` are committed
- [x] Processed data reviewed before commit: checked at each phase close
- [x] Large files handled appropriately: the pre-commit hook blocks files over 5 MB
- [x] License requirements reviewed

---

# Data Usage & Licensing

| Dataset | License / Usage Terms | Compliant |
|----------|-----------------------|-----------|
| UCI Online Retail II | CC BY 4.0: sharing and adaptation allowed with credit. Cite Chen, D. (2012), Online Retail II [Dataset], UCI Machine Learning Repository, https://doi.org/10.24432/C5CG6D | Yes: credited in the README and PROJECT_INFO.md; the data file is not redistributed |

---

# Security Risks

| Risk | Potential Impact | Mitigation | Status |
|------|------------------|------------|--------|
| A processed file or DuckDB database holding every row is committed | The full dataset is republished from this repository | `data/processed/*`, `*.duckdb` and `*.duckdb.wal` ignored; files staged by name; 5 MB hook | Controlled |
| Customer-level tables (one row per customer) saved to `outputs/` | Customer IDs with values are published with the results | Only aggregated tables go to `outputs/`; checked at each phase close | Controlled: no committed CSV has a Customer ID column (2026-12-10) |

---

# Final Security Checklist

- [x] Repository safe for publication: full-history secret scan passed (2026-12-10)
- [x] No sensitive files tracked by Git
- [x] Documentation reviewed
- [x] Dataset permissions confirmed: CC BY 4.0, credited
- [x] Project ready for public release

---

# Notes

The project uses no credentials: the data is a public file read from disk, and DuckDB runs in the Python process.
