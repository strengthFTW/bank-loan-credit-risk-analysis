-- Bank Loan Portfolio Analysis
-- PostgreSQL adaptation of the supplied reference SQL.
-- Run after importing the CSV into bank_loan_data.

-- 1. Data validation
SELECT COUNT(*) AS total_records, COUNT(DISTINCT id) AS unique_loans
FROM bank_loan_data;

-- 2. Portfolio KPIs
SELECT COUNT(*) AS total_funded_loans,
       SUM(loan_amount) AS total_funded_amount,
       SUM(total_payment) AS total_received_amount,
       ROUND(AVG(int_rate)*100, 2) AS avg_interest_rate_pct,
       ROUND(AVG(dti)*100, 2) AS avg_dti_pct
FROM bank_loan_data;

-- 3. Monthly issuance cohorts (payments are cumulative, not monthly collections)
SELECT DATE_TRUNC('month', issue_date)::date AS issue_month,
       COUNT(*) AS total_funded_loans,
       SUM(loan_amount) AS funded_amount,
       SUM(total_payment) AS cumulative_received_amount,
       ROUND(AVG(int_rate)*100, 2) AS avg_interest_rate_pct,
       ROUND(AVG(dti)*100, 2) AS avg_dti_pct
FROM bank_loan_data
GROUP BY 1 ORDER BY 1;

-- 4. Comparable month-to-date issuance periods
WITH cutoff AS (
    SELECT EXTRACT(DAY FROM MAX(issue_date))::int AS last_day
    FROM bank_loan_data
)
SELECT DATE_TRUNC('month', issue_date)::date AS issue_month,
       COUNT(*) AS funded_loans,
       SUM(loan_amount) AS funded_amount,
       SUM(total_payment) AS cumulative_received_amount,
       ROUND(AVG(int_rate)*100, 2) AS avg_interest_rate_pct,
       ROUND(AVG(dti)*100, 2) AS avg_dti_pct
FROM bank_loan_data CROSS JOIN cutoff
WHERE issue_date >= DATE '2021-11-01' AND issue_date < DATE '2022-01-01'
  AND EXTRACT(DAY FROM issue_date) <= last_day
GROUP BY 1 ORDER BY 1;

-- 5. Loan status breakdown
SELECT loan_status, COUNT(*) AS funded_loans,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (), 2) AS portfolio_share_pct,
       SUM(loan_amount) AS funded_amount,
       SUM(total_payment) AS received_amount,
       ROUND(AVG(int_rate)*100, 2) AS avg_interest_rate_pct,
       ROUND(AVG(dti)*100, 2) AS avg_dti_pct
FROM bank_loan_data GROUP BY loan_status ORDER BY funded_loans DESC;

-- 6. December issuance by status
SELECT loan_status, SUM(total_payment) AS cumulative_received_amount,
       SUM(loan_amount) AS funded_amount
FROM bank_loan_data
WHERE issue_date >= DATE '2021-12-01' AND issue_date < DATE '2022-01-01'
GROUP BY loan_status;

-- 7. Portfolio by address_state
SELECT address_state, COUNT(*) AS funded_loans,
       SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount
FROM bank_loan_data GROUP BY address_state ORDER BY funded_loans DESC;

-- 8. Portfolio by term
SELECT term, COUNT(*) AS funded_loans,
       SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount
FROM bank_loan_data GROUP BY term ORDER BY term;

-- 9. Portfolio by emp_length
SELECT emp_length, COUNT(*) AS funded_loans,
       SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount
FROM bank_loan_data GROUP BY emp_length ORDER BY funded_loans DESC;

-- 10. Portfolio by purpose
SELECT purpose, COUNT(*) AS funded_loans,
       SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount
FROM bank_loan_data GROUP BY purpose ORDER BY funded_loans DESC;

-- 11. Portfolio by home_ownership
SELECT home_ownership, COUNT(*) AS funded_loans,
       SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount
FROM bank_loan_data GROUP BY home_ownership ORDER BY funded_loans DESC;

-- 12. Grade A California loans by home ownership
SELECT home_ownership, COUNT(*) AS funded_loans,
       SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount
FROM bank_loan_data WHERE grade = 'A' AND address_state = 'CA'
GROUP BY home_ownership ORDER BY funded_loans DESC;

-- Additional credit risk analysis
-- 13. Observed charge-off rate by grade
SELECT grade, COUNT(*) AS funded_loans,
       COUNT(*) FILTER (WHERE loan_status = 'Charged Off') AS charged_off_loans,
       ROUND(100.0*COUNT(*) FILTER (WHERE loan_status = 'Charged Off')/COUNT(*), 2) AS charge_off_rate_pct
FROM bank_loan_data GROUP BY grade ORDER BY grade;

-- 14. Observed charge-off rate by DTI band (DTI stored as fraction)
WITH bands AS (
    SELECT loan_status, CASE WHEN dti < 0.10 THEN '01: Below 10%'
        WHEN dti < 0.20 THEN '02: 10-20%'
        WHEN dti < 0.30 THEN '03: 20-30%'
        ELSE '04: 30% and above' END AS dti_band
    FROM bank_loan_data WHERE dti IS NOT NULL
)
SELECT dti_band, COUNT(*) AS funded_loans,
       ROUND(100.0*COUNT(*) FILTER (WHERE loan_status = 'Charged Off')/COUNT(*), 2) AS charge_off_rate_pct
FROM bands GROUP BY dti_band ORDER BY dti_band;

-- 15. Average loan-to-annual-income ratio by loan status
SELECT loan_status, COUNT(*) AS funded_loans,
       ROUND(AVG(loan_amount/NULLIF(annual_income,0))*100, 2) AS avg_loan_to_income_pct
FROM bank_loan_data WHERE annual_income > 0 GROUP BY loan_status;

-- 16. Observed charge-off rate by purpose
SELECT purpose, COUNT(*) AS funded_loans,
       COUNT(*) FILTER (WHERE loan_status = 'Charged Off') AS charged_off_loans,
       ROUND(100.0*COUNT(*) FILTER (WHERE loan_status = 'Charged Off')/COUNT(*), 2) AS charge_off_rate_pct
FROM bank_loan_data GROUP BY purpose ORDER BY charge_off_rate_pct DESC;

-- 17. Original funded exposure of charged-off loans by grade (not actual loss)
SELECT grade, COUNT(*) AS charged_off_loans,
       SUM(loan_amount) AS charged_off_funded_exposure,
       SUM(total_payment) AS cumulative_received_amount
FROM bank_loan_data WHERE loan_status = 'Charged Off'
GROUP BY grade ORDER BY charged_off_funded_exposure DESC;
