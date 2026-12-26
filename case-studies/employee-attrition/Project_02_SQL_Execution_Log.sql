-- =====================================================================
-- PROJECT 02: EMPLOYEE ATTRITION & WORKFORCE ANALYTICS
-- SQL execution and validation log
-- Analyst: Alanna Thornton
-- Dialect: GoogleSQL (BigQuery)
-- Source: IBM HR Analytics Employee Attrition (fictional data)
-- https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset
-- Raw table: YOUR_PROJECT_ID.employee_attrition.employees_raw
-- Reported results were compared with the source CSV where applicable.
-- Steps 07, 15 and 22 use equivalent SQL for reproducibility.
-- Findings show associations, not causation.
-- =====================================================================

-- 01 | PREPARE | Task 2f.1: Preview records
-- Preview 10 records to understand the data.
SELECT *
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`
LIMIT 10;

-- 02 | PREPARE | Task 2f.2: Count employee records
-- Result: 1,470 records; matches the source CSV (35 columns).
SELECT COUNT(*) AS total_employees
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`;

-- 03 | PREPARE | Task 2f.3: Check unique employee IDs
-- Result: 1,470 unique employee IDs; no missing IDs in the source.
SELECT COUNT(DISTINCT EmployeeNumber) AS unique_employees
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`;

-- 04 | PREPARE | Task 2f.4: Inspect attrition values and counts
-- Result: FALSE = 1,233; TRUE = 237. Matches the CSV's No/Yes counts.
SELECT
  Attrition,
  COUNT(*) AS employee_count
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`
GROUP BY Attrition;

-- 05 | PREPARE | Task 2f.5: Inspect column schema and data types
-- BigQuery schema: EmployeeNumber, JobSatisfaction, MonthlyIncome and
-- YearsAtCompany are INTEGER; Attrition and OverTime are BOOLEAN;
-- Department is STRING. All seven fields are nullable.

-- 06 | PROCESS | Task 3a: Check missing attrition values
-- Result: 0 missing attrition values.
SELECT COUNT(*) AS missing_attrition
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`
WHERE Attrition IS NULL;

-- 07 | PROCESS | Task 3b: Check missing values in analytical variables
-- Result: 0 missing values in each of the five fields.
SELECT
  COUNTIF(JobSatisfaction IS NULL) AS missing_job_satisfaction,
  COUNTIF(OverTime IS NULL) AS missing_overtime,
  COUNTIF(MonthlyIncome IS NULL) AS missing_monthly_income,
  COUNTIF(Department IS NULL) AS missing_department,
  COUNTIF(YearsAtCompany IS NULL) AS missing_years_at_company
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`;

-- 08 | PROCESS | Task 3c: Validate satisfaction rating values
-- Result: 1, 2, 3, 4. All ratings are within the expected range.
SELECT DISTINCT JobSatisfaction
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`
ORDER BY JobSatisfaction ASC;

-- 09 | PROCESS | Task 3d.1: Validate overtime categories
-- Result: FALSE, TRUE.
SELECT DISTINCT OverTime
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`
ORDER BY OverTime ASC;

-- 10 | PROCESS | Task 3d.2: Validate department categories
-- Result: Human Resources, Research & Development, Sales.
SELECT DISTINCT Department
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`
ORDER BY Department ASC;

-- 11 | PROCESS | Task 3e: Validate numeric ranges
-- Result: Monthly income ranges from 1,009 to 19,999.
-- Tenure ranges from 0 to 40 years; 0 means less than one completed year.
SELECT
  MIN(MonthlyIncome) AS min_monthly_income,
  MAX(MonthlyIncome) AS max_monthly_income,
  MIN(YearsAtCompany) AS min_years_at_company,
  MAX(YearsAtCompany) AS max_years_at_company
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`;

-- 12 | PROCESS | Task 3f: Check tenure against total working years
-- Result: 0 employees with tenure greater than total working years.
-- The source CSV also has no missing values in either field.
SELECT COUNT(*) AS inconsistent_tenure
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`
WHERE YearsAtCompany > TotalWorkingYears;

-- 13 | PROCESS | Task 3g: Create the analysis-ready table
-- Create a working copy without changing the original data.
CREATE TABLE `YOUR_PROJECT_ID.employee_attrition.employees_cleaned` AS
SELECT *
FROM `YOUR_PROJECT_ID.employee_attrition.employees_raw`;

-- 14 | PROCESS | Task 3h: Validate cleaned-table record count
-- Result: 1,470 records, matching the raw table.
SELECT COUNT(*) AS total_records
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`;

-- 15 | PROCESS | Task 3i: Verify employee ID uniqueness in working table
-- Result: 1,470 unique employee IDs, matching the raw table.
SELECT COUNT(DISTINCT EmployeeNumber) AS unique_employees
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`;

-- 16 | PROCESS | Task 3j: Reconcile attrition counts in the working table
-- Result: FALSE = 1,233; TRUE = 237, matching the raw table.
SELECT
  Attrition,
  COUNT(*) AS employee_count
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`
GROUP BY Attrition;

-- 17 | ANALYZE | Task 4a: Calculate overall attrition percentage
-- Result: 1,470 employees; 237 left (16.12%); 1,233 retained (83.88%).
-- These are observed proportions, not annual turnover rates.
SELECT
  COUNT(*) AS total_employees,
  COUNTIF(Attrition = TRUE) AS employees_left,
  ROUND((COUNTIF(Attrition = TRUE) / COUNT(*)) * 100, 2) AS attrition_percentage
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`;

-- 18 | ANALYZE | Task 4b: Attrition by job satisfaction level
-- Rating | Total employees | Employees left | Attrition (%)
--      1 |             289 |             66 |        22.84
--      2 |             280 |             46 |        16.43
--      3 |             442 |             73 |        16.52
--      4 |             459 |             52 |        11.33
-- Attrition is highest at rating 1 and lowest at rating 4.
SELECT
  JobSatisfaction,
  COUNT(*) AS total_employees,
  COUNTIF(Attrition = TRUE) AS employees_left,
  ROUND((COUNTIF(Attrition = TRUE) / COUNT(*)) * 100, 2) AS attrition_percentage
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction ASC;

-- 19 | ANALYZE | Task 4c: Attrition by overtime status
-- Overtime | Total employees | Employees left | Attrition (%)
-- FALSE    |            1054 |            110 |        10.44
-- TRUE     |             416 |            127 |        30.53
-- Overtime is associated with 20.09 percentage points higher attrition.
SELECT
  OverTime,
  COUNT(*) AS total_employees,
  COUNTIF(Attrition = TRUE) AS employees_left,
  ROUND((COUNTIF(Attrition = TRUE) / COUNT(*)) * 100, 2) AS attrition_percentage
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`
GROUP BY OverTime
ORDER BY OverTime ASC;

-- 20 | ANALYZE | Task 4d.1: Calculate mean monthly income
-- Result: Mean monthly income = 6,502.93.
SELECT
  ROUND(AVG(MonthlyIncome), 2) AS avg_monthly
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`;

-- 21 | ANALYZE | Task 4d.2: Calculate median monthly income
-- Result: Median monthly income = 4,919.
-- The mean is higher than the median, suggesting right-skewed income.
SELECT DISTINCT
  PERCENTILE_CONT(MonthlyIncome, 0.5) OVER () AS median_monthly
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`;

-- 22 | ANALYZE | Task 4d.3: Compare attrition by median-based income groups
-- Use the median to split employees into two equal groups.
-- No employee earns exactly 4,919.
-- Income group | Total employees | Employees left | Attrition (%)
-- High Income  |             735 |             77 |        10.48
-- Low Income   |             735 |            160 |        21.77
-- Lower-income employees have 11.29 percentage points higher attrition.
SELECT
  CASE
    WHEN MonthlyIncome <= 4919 THEN 'Low Income'
    ELSE 'High Income'
  END AS income_group,
  COUNT(*) AS total_employees,
  COUNTIF(Attrition = TRUE) AS employees_left,
  ROUND((COUNTIF(Attrition = TRUE) / COUNT(*)) * 100, 2) AS attrition_percentage
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`
GROUP BY income_group
ORDER BY income_group ASC;

-- 23 | ANALYZE | Task 4e: Attrition by department
-- Department              | Total employees | Employees left | Attrition (%)
-- Sales                   |             446 |             92 |        20.63
-- Human Resources         |              63 |             12 |        19.05
-- Research & Development  |             961 |            133 |        13.84
-- Sales has the highest rate. HR has a smaller employee count.
SELECT
  Department,
  COUNT(*) AS total_employees,
  COUNTIF(Attrition = TRUE) AS employees_left,
  ROUND((COUNTIF(Attrition = TRUE) / COUNT(*)) * 100, 2) AS attrition_percentage
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`
GROUP BY Department
ORDER BY attrition_percentage DESC;

-- 24 | ANALYZE | Task 4f: Attrition by tenure
-- Custom tenure groups use completed years: 0–1, 2–5, 6–10, and 11+.
-- Tenure group       | Total employees | Employees left | Attrition (%)
-- Early Tenure       |             215 |             75 |        34.88
-- Developing Tenure  |             561 |             87 |        15.51
-- Established Tenure |             448 |             55 |        12.28
-- Long Tenure        |             246 |             20 |         8.13
-- Attrition is highest among employees with 0–1 completed years.
-- This is not a first-year turnover rate.
SELECT
  CASE
    WHEN YearsAtCompany <= 1 THEN 'Early Tenure'
    WHEN YearsAtCompany <= 5 THEN 'Developing Tenure'
    WHEN YearsAtCompany <= 10 THEN 'Established Tenure'
    WHEN YearsAtCompany >= 11 THEN 'Long Tenure'
  END AS tenure_status,
  COUNT(*) AS total_employees,
  COUNTIF(Attrition = TRUE) AS employees_left,
  ROUND((COUNTIF(Attrition = TRUE) / COUNT(*)) * 100, 2) AS attrition_percentage
FROM `YOUR_PROJECT_ID.employee_attrition.employees_cleaned`
GROUP BY tenure_status
ORDER BY attrition_percentage DESC;
