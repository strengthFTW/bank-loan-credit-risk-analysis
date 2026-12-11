# Bank Loan Portfolio & Credit Risk Analysis

## Overview

An end-to-end banking analytics project examining 38,576 loan records to evaluate lending performance, borrower characteristics, repayment outcomes and credit risk.

The project combines Python, PostgreSQL and Power BI to analyze loan portfolio performance and identify high-risk borrower segments.

## Tech Stack

- **Python:** Pandas, NumPy, Matplotlib, Seaborn, Plotly
- **SQL:** PostgreSQL, pgAdmin
- **Visualization:** Power BI
- **Environment:** Jupyter Notebook

## Key Performance Indicators

| Metric | Value |
|---|---:|
| Total Loans | 38,576 |
| Total Funded Amount | $435.76M |
| Total Amount Received | $473.07M |
| Average Interest Rate | 12.05% |
| Average DTI | 13.33% |
| Observed Charge-off Rate | 13.82% |

## Project Workflow

1. Data preparation and exploratory analysis using Python.
2. Database setup and data import into PostgreSQL.
3. SQL-based portfolio and credit risk analysis.
4. Interactive dashboard visualization using Power BI.
5. Interpretation of lending performance and borrower risk.

## Dashboard

### Summary

![Summary](images/summary.png)

### Overview

![Overview](images/overview.png)

### Details

![Details](images/details.png)

## Key Insights

- Approximately 83.33% of loans are fully paid, while 13.82% are charged off.
- Lower credit grades exhibit higher observed charge-off rates.
- Grade G loans have approximately 5.5 times the observed charge-off rate of Grade A loans.
- Borrower income, debt-to-income ratio, loan purpose and credit grade provide useful dimensions for risk segmentation.

## Project Structure

| Directory | Description |
|---|---|
| `data/` | Loan dataset |
| `notebooks/` | Python exploratory analysis |
| `sql/` | PostgreSQL analytical queries |
| `dashboard/` | Power BI dashboard |
| `images/` | Dashboard screenshots |

## Limitations

Current loans have unresolved repayment outcomes. Observed charge-off rates do not represent predicted default probabilities, and the difference between funded and received amounts does not represent net profit.

Original license retained.
