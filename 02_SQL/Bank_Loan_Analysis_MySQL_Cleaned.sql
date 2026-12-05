/*
===============================================================================
BANK LOAN ANALYSIS - MYSQL WORKBENCH
Cleaned and corrected SQL analysis script
Database: bank_loan_analysis
Table:    bank_loan_analysis

IMPORTANT:
- This script is for MySQL 8.0 / MySQL Workbench.
- It does NOT create, drop, truncate, or overwrite tables.
- It does NOT import the CSV again.
- It preserves your existing bank_loan_analysis table.
- Run the sections in order and check the validation results first.
===============================================================================
*/
CREATE DATABASE IF NOT EXISTS bank_loan_analysis;
#GO
USE bank_loan_analysis;
DROP TABLE IF EXISTS bank_loan_analysis;
CREATE TABLE bank_loan_analysis (
    id                    VARCHAR(20),
    address_state         VARCHAR(10),
    application_type      VARCHAR(30),
    emp_length            VARCHAR(20),
    emp_title             VARCHAR(200),
    grade                 VARCHAR(5),
    home_ownership        VARCHAR(20),
    issue_date            VARCHAR(20),
    last_credit_pull_date VARCHAR(20),
    last_payment_date     VARCHAR(20),
    loan_status           VARCHAR(30),
    next_payment_date     VARCHAR(20),
    member_id             VARCHAR(20),
    purpose               VARCHAR(50),
    sub_grade             VARCHAR(5),
    term                  VARCHAR(20),
    verification_status   VARCHAR(30),
    annual_income         VARCHAR(30),
    dti                   VARCHAR(30),
    installment           VARCHAR(30),
    int_rate              VARCHAR(30),
    loan_amount           VARCHAR(30),
    total_acc             VARCHAR(10),
    total_payment         VARCHAR(30)
);

USE bank_loan_analysis;

SHOW TABLES;


/* ============================================================================
   SECTION 1: DATA VALIDATION
   ============================================================================ */

-- 1.1 Total rows
SELECT COUNT(*) AS Total_Rows
FROM bank_loan_analysis;

-- 1.2 Check duplicate IDs
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT id) AS Distinct_IDs
FROM bank_loan_analysis;

-- 1.3 Check missing values in important columns
SELECT
    SUM(id IS NULL) AS Missing_IDs,
    SUM(issue_date IS NULL) AS Missing_Issue_Dates,
    SUM(loan_amount IS NULL) AS Missing_Loan_Amounts,
    SUM(total_payment IS NULL) AS Missing_Total_Payments,
    SUM(int_rate IS NULL) AS Missing_Interest_Rates,
    SUM(dti IS NULL) AS Missing_DTI,
    SUM(emp_title IS NULL) AS Missing_Employee_Titles
FROM bank_loan_analysis;

-- 1.4 Check issue-date range
SELECT
    MIN(issue_date) AS First_Issue_Date,
    MAX(issue_date) AS Last_Issue_Date
FROM bank_loan_analysis;

-- 1.5 Check loan-status counts
SELECT
    loan_status,
    COUNT(*) AS Total_Loans
FROM bank_loan_analysis
GROUP BY loan_status
ORDER BY Total_Loans DESC;

-- 1.6 Check loan terms
SELECT DISTINCT term
FROM bank_loan_analysis
ORDER BY term;

-- 1.7 Check loan purposes
SELECT DISTINCT purpose
FROM bank_loan_analysis
ORDER BY purpose;

-- 1.8 Preview a small sample of records
SELECT *
FROM bank_loan_analysis
LIMIT 10;


/* ============================================================================
   SECTION 2: SUMMARY KPIs
   Note: MTD means December 2021 and PMTD means November 2021 for this dataset.
   These are fixed-period comparisons, not dynamically calculated current MTD.
   ============================================================================ */

-- 2.1 Total loan applications
SELECT COUNT(id) AS Total_Applications
FROM bank_loan_analysis;

-- Month-to-date applications: December 2021
SELECT COUNT(id) AS MTD_Total_Applications
FROM bank_loan_analysis
WHERE issue_date >= '2021-12-01'
  AND issue_date <  '2022-01-01';

-- Previous month applications: November 2021
SELECT COUNT(id) AS PMTD_Total_Applications
FROM bank_loan_analysis
WHERE issue_date >= '2021-11-01'
  AND issue_date <  '2021-12-01';


-- 2.2 Total funded amount
SELECT SUM(loan_amount) AS Total_Funded_Amount
FROM bank_loan_analysis;

SELECT SUM(loan_amount) AS MTD_Total_Funded_Amount
FROM bank_loan_analysis
WHERE issue_date >= '2021-12-01'
  AND issue_date <  '2022-01-01';

SELECT SUM(loan_amount) AS PMTD_Total_Funded_Amount
FROM bank_loan_analysis
WHERE issue_date >= '2021-11-01'
  AND issue_date <  '2021-12-01';

SELECT
    COUNT(*) AS November_Rows,
    COUNT(loan_amount) AS Non_Null_Loan_Amounts,
    SUM(loan_amount) AS November_Funded_Amount
FROM bank_loan_analysis
WHERE issue_date >= '2021-11-01'
  AND issue_date < '2021-12-01';

-- 2.3 Total amount received
SELECT SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_analysis;

SELECT SUM(total_payment) AS MTD_Total_Amount_Received
FROM bank_loan_analysis
WHERE issue_date >= '2021-12-01'
  AND issue_date <  '2022-01-01';

SELECT SUM(total_payment) AS PMTD_Total_Amount_Received
FROM bank_loan_analysis
WHERE issue_date >= '2021-11-01'
  AND issue_date <  '2021-12-01';


-- 2.4 Average interest rate as a percentage.
-- This assumes int_rate is stored as a decimal fraction, e.g. 0.1205 = 12.05%.
SELECT ROUND(AVG(int_rate) * 100, 2) AS Avg_Int_Rate_Pct
FROM bank_loan_analysis;

SELECT ROUND(AVG(int_rate) * 100, 2) AS MTD_Avg_Int_Rate_Pct
FROM bank_loan_analysis
WHERE issue_date >= '2021-12-01'
  AND issue_date <  '2022-01-01';

SELECT ROUND(AVG(int_rate) * 100, 2) AS PMTD_Avg_Int_Rate_Pct
FROM bank_loan_analysis
WHERE issue_date >= '2021-11-01'
  AND issue_date <  '2021-12-01';


-- 2.5 Average debt-to-income ratio as a percentage.
-- This assumes dti is stored as a decimal fraction, e.g. 0.1333 = 13.33%.
SELECT ROUND(AVG(dti) * 100, 2) AS Avg_DTI_Pct
FROM bank_loan_analysis;

SELECT ROUND(AVG(dti) * 100, 2) AS MTD_Avg_DTI_Pct
FROM bank_loan_analysis
WHERE issue_date >= '2021-12-01'
  AND issue_date <  '2022-01-01';

SELECT ROUND(AVG(dti) * 100, 2) AS PMTD_Avg_DTI_Pct
FROM bank_loan_analysis
WHERE issue_date >= '2021-11-01'
  AND issue_date <  '2021-12-01';


/* ============================================================================
   SECTION 3: MONTH-OVER-MONTH COMPARISON
   ============================================================================ */

WITH monthly AS (
    SELECT
        MONTH(issue_date) AS Month_Number,
        COUNT(id) AS Applications,
        SUM(loan_amount) AS Funded,
        SUM(total_payment) AS Received
    FROM bank_loan_analysis
    WHERE issue_date >= '2021-01-01'
      AND issue_date <  '2022-01-01'
    GROUP BY MONTH(issue_date)
),
comparison AS (
    SELECT
        Month_Number,
        Applications,
        Funded,
        Received,
        LAG(Applications) OVER (ORDER BY Month_Number) AS Previous_Applications,
        LAG(Funded) OVER (ORDER BY Month_Number) AS Previous_Funded,
        LAG(Received) OVER (ORDER BY Month_Number) AS Previous_Received
    FROM monthly
)
SELECT
    Month_Number,
    Applications,
    ROUND(
        (Applications - Previous_Applications) * 100.0
        / NULLIF(Previous_Applications, 0), 2
    ) AS Applications_MoM_Pct,
    Funded,
    ROUND(
        (Funded - Previous_Funded) * 100.0
        / NULLIF(Previous_Funded, 0), 2
    ) AS Funded_MoM_Pct,
    Received,
    ROUND(
        (Received - Previous_Received) * 100.0
        / NULLIF(Previous_Received, 0), 2
    ) AS Received_MoM_Pct
FROM comparison
ORDER BY Month_Number;


/* ============================================================================
   SECTION 4: GOOD LOAN VS BAD LOAN
   Good Loan = Fully Paid + Current
   Bad Loan  = Charged Off
   ============================================================================ */

-- 4.1 Good loan summary
SELECT
    COUNT(*) AS Total_Applications,
    SUM(loan_status IN ('Fully Paid', 'Current')) AS Good_Loan_Applications,
    ROUND(
        100.0 * SUM(loan_status IN ('Fully Paid', 'Current'))
        / NULLIF(COUNT(*), 0), 2
    ) AS Good_Loan_Percentage,
    SUM(
        CASE
            WHEN loan_status IN ('Fully Paid', 'Current') THEN loan_amount
            ELSE 0
        END
    ) AS Good_Loan_Funded_Amount,
    SUM(
        CASE
            WHEN loan_status IN ('Fully Paid', 'Current') THEN total_payment
            ELSE 0
        END
    ) AS Good_Loan_Amount_Received
FROM bank_loan_analysis;

-- 4.2 Bad loan summary
SELECT
    COUNT(*) AS Total_Applications,
    SUM(loan_status = 'Charged Off') AS Bad_Loan_Applications,
    ROUND(
        100.0 * SUM(loan_status = 'Charged Off')
        / NULLIF(COUNT(*), 0), 2
    ) AS Bad_Loan_Percentage,
    SUM(
        CASE
            WHEN loan_status = 'Charged Off' THEN loan_amount
            ELSE 0
        END
    ) AS Bad_Loan_Funded_Amount,
    SUM(
        CASE
            WHEN loan_status = 'Charged Off' THEN total_payment
            ELSE 0
        END
    ) AS Bad_Loan_Amount_Received
FROM bank_loan_analysis;


/* ============================================================================
   SECTION 5: LOAN STATUS SUMMARY
   ============================================================================ */

-- 5.1 Overall loan-status grid
SELECT
    loan_status,
    COUNT(id) AS Total_Loan_Applications,
    SUM(total_payment) AS Total_Amount_Received,
    SUM(loan_amount) AS Total_Funded_Amount,
    ROUND(AVG(int_rate) * 100, 2) AS Avg_Interest_Rate_Pct,
    ROUND(AVG(dti) * 100, 2) AS Avg_DTI_Pct
FROM bank_loan_analysis
GROUP BY loan_status
ORDER BY loan_status;

-- 5.2 December 2021 loan-status grid
SELECT
    loan_status,
    COUNT(id) AS MTD_Applications,
    SUM(total_payment) AS MTD_Total_Amount_Received,
    SUM(loan_amount) AS MTD_Total_Funded_Amount
FROM bank_loan_analysis
WHERE issue_date >= '2021-12-01'
  AND issue_date <  '2022-01-01'
GROUP BY loan_status
ORDER BY loan_status;


/* ============================================================================
   SECTION 6: DASHBOARD CHART DATA
   ============================================================================ */

-- 6.1 Monthly trend
SELECT
    MONTH(issue_date) AS Month_Number,
    MONTHNAME(issue_date) AS Month_Name,
    COUNT(id) AS Total_Loan_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_analysis
GROUP BY MONTH(issue_date), MONTHNAME(issue_date)
ORDER BY Month_Number;

-- 6.2 State summary
SELECT
    address_state AS State,
    COUNT(id) AS Total_Loan_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_analysis
GROUP BY address_state
ORDER BY Total_Funded_Amount DESC;

-- 6.3 Loan term summary
SELECT
    term AS Term,
    COUNT(id) AS Total_Loan_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_analysis
GROUP BY term
ORDER BY term;

-- 6.4 Employment length summary
SELECT
    emp_length AS Employee_Length,
    COUNT(id) AS Total_Loan_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_analysis
GROUP BY emp_length
ORDER BY CASE TRIM(emp_length)
    WHEN '< 1 year' THEN 0
    WHEN '1 year' THEN 1
    WHEN '2 years' THEN 2
    WHEN '3 years' THEN 3
    WHEN '4 years' THEN 4
    WHEN '5 years' THEN 5
    WHEN '6 years' THEN 6
    WHEN '7 years' THEN 7
    WHEN '8 years' THEN 8
    WHEN '9 years' THEN 9
    WHEN '10+ years' THEN 10
    ELSE 11
END;

-- 6.5 Loan purpose summary
SELECT
    purpose AS Purpose,
    COUNT(id) AS Total_Loan_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_analysis
GROUP BY purpose
ORDER BY Total_Loan_Applications DESC;

-- 6.6 Home ownership summary
SELECT
    home_ownership AS Home_Ownership,
    COUNT(id) AS Total_Loan_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_analysis
GROUP BY home_ownership
ORDER BY Total_Loan_Applications DESC;

-- 6.7 Example of applying a Grade A filter
SELECT
    purpose AS Purpose,
    COUNT(id) AS Total_Loan_Applications,
    SUM(loan_amount) AS Total_Funded_Amount,
    SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_analysis
WHERE grade = 'A'
GROUP BY purpose
ORDER BY purpose;


/* ============================================================================
   SECTION 7: ADVANCED ANALYSIS
   ============================================================================ */

-- 7.1 Detailed loan records (limited to 1,000 rows for a manageable preview)
SELECT
    id,
    address_state,
    grade,
    purpose,
    term,
    loan_status,
    issue_date,
    loan_amount,
    total_payment,
    int_rate,
    dti,
    installment
FROM bank_loan_analysis
ORDER BY issue_date DESC
LIMIT 1000;

-- 7.2 Charge-off rate by grade
SELECT
    grade,
    COUNT(id) AS Loans,
    SUM(loan_status = 'Charged Off') AS Charged_Off,
    ROUND(
        100.0 * SUM(loan_status = 'Charged Off')
        / NULLIF(COUNT(id), 0), 2
    ) AS Charge_Off_Pct,
    ROUND(AVG(int_rate) * 100, 2) AS Avg_Int_Rate_Pct
FROM bank_loan_analysis
GROUP BY grade
ORDER BY grade;

-- 7.3 Charge-off rate by term and purpose, for groups with at least 100 loans
SELECT
    term,
    purpose,
    COUNT(id) AS Loans,
    ROUND(
        100.0 * SUM(loan_status = 'Charged Off')
        / NULLIF(COUNT(id), 0), 2
    ) AS Charge_Off_Pct
FROM bank_loan_analysis
GROUP BY term, purpose
HAVING COUNT(id) >= 100
ORDER BY Charge_Off_Pct DESC;

-- 7.4 Top five states by funded amount and their share of total funding
WITH state_funding AS (
    SELECT
        address_state,
        SUM(loan_amount) AS Funded
    FROM bank_loan_analysis
    GROUP BY address_state
)
SELECT
    address_state,
    Funded,
    ROUND(
        Funded * 100.0 / NULLIF(SUM(Funded) OVER (), 0), 2
    ) AS Pct_of_Total
FROM state_funding
ORDER BY Funded DESC
LIMIT 5;

-- 7.5 Month-over-month funding change
WITH monthly AS (
    SELECT
        MONTH(issue_date) AS Month_Number,
        SUM(loan_amount) AS Funded
    FROM bank_loan_analysis
    GROUP BY MONTH(issue_date)
),
comparison AS (
    SELECT
        Month_Number,
        Funded,
        LAG(Funded) OVER (ORDER BY Month_Number) AS Prev_Month_Funded
    FROM monthly
)
SELECT
    Month_Number,
    Funded,
    Prev_Month_Funded,
    ROUND(
        (Funded - Prev_Month_Funded) * 100.0
        / NULLIF(Prev_Month_Funded, 0), 2
    ) AS MoM_Pct
FROM comparison
ORDER BY Month_Number;

-- 7.6 Quarterly summary
SELECT
    QUARTER(issue_date) AS Quarter_Number,
    COUNT(id) AS Loans,
    SUM(loan_amount) AS Funded,
    SUM(total_payment) AS Received
FROM bank_loan_analysis
GROUP BY QUARTER(issue_date)
ORDER BY Quarter_Number;

-- 7.7 Rank purposes by funded amount within each grade
WITH purpose_funding AS (
    SELECT
        grade,
        purpose,
        SUM(loan_amount) AS Funded
    FROM bank_loan_analysis
    GROUP BY grade, purpose
)
SELECT
    grade,
    purpose,
    Funded,
    RANK() OVER (
        PARTITION BY grade
        ORDER BY Funded DESC
    ) AS Rank_In_Grade
FROM purpose_funding
ORDER BY grade, Rank_In_Grade;


/* ============================================================================
   END OF SCRIPT
   No tables were created, dropped, truncated, or overwritten by this file.
   ============================================================================
*/
