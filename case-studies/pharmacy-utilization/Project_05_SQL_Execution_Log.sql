-- Project 05: Pharmacy Utilization & Medication Cost Analytics
-- SQL Execution Log
-- Analyst: Alanna Thornton
-- Dialect: GoogleSQL (BigQuery)
-- Dataset: YOUR_PROJECT_ID.P5BCV
-- Statements are recorded in execution order; run individually.
-- Notes summarize outcomes without output dumps.

-- Query 01: Validate PDE raw schema
SELECT
  column_name,
  data_type,
  is_nullable
FROM `YOUR_PROJECT_ID.P5BCV.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'pde_raw'
ORDER BY ordinal_position;

/*
## Notes
All 36 column names and their order match the original PDE file. All fields are nullable
STRINGs to preserve source formats and leading zeros before controlled type conversion.
No schema discrepancies were found.
*/
-- Query 02: Validate beneficiary raw schema
SELECT
  column_name,
  data_type,
  is_nullable
FROM `YOUR_PROJECT_ID.P5BCV.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'beneficiary_raw'
ORDER BY ordinal_position;

/*
## Notes
All 185 column names and their order match the combined source file. All fields are
nullable STRINGs. No schema discrepancies were found.
*/

-- Query 03: Confirm raw table schema counts
SELECT
  table_name,
  COUNT(*) AS total_columns,
  COUNTIF(data_type = 'STRING') AS string_columns,
  COUNTIF(is_nullable = 'YES') AS nullable_columns
FROM `YOUR_PROJECT_ID.P5BCV.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name IN ('pde_raw', 'beneficiary_raw')
GROUP BY table_name
ORDER BY table_name;

/*
## Notes
Both tables contain the expected 221 columns in total. Every field is a nullable STRING,
confirming the intended raw schemas.
*/

-- Query 04: Reconcile raw table record counts
SELECT
  'pde_raw' AS table_name,
  COUNT(*) AS total_records
FROM `YOUR_PROJECT_ID.P5BCV.pde_raw`

UNION ALL

SELECT
  'beneficiary_raw' AS table_name,
  COUNT(*) AS total_records
FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_raw`;

/*
## Notes
Both table counts match the source files: 515,520 prescription events and 86,917
beneficiary-year records. No row-count discrepancies were found during import.
*/

-- Query 05: Validate prescription event IDs
SELECT COUNT(DISTINCT PDE_ID) AS unique_pdeid
FROM `YOUR_PROJECT_ID.P5BCV.pde_raw`

/*
## Notes
All 515,520 prescription event IDs are distinct, matching the total record count. No
duplicate or NULL PDE IDs were found.
*/

-- Query 06: Count distinct beneficiaries across all years
SELECT COUNT(DISTINCT BENE_ID) AS unique_bene
FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_raw`

/*
## Notes
The 86,917 beneficiary-year records represent 10,000 distinct beneficiaries. This matches
the combined source file. Repeated IDs across enrollment years are expected.
*/

-- Query 07: Validate annual beneficiary uniqueness
SELECT 
  BENE_ENROLLMT_REF_YR,
  COUNT(*) AS total_records,
COUNT(DISTINCT BENE_ID) AS unique_bene
FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_raw`
GROUP BY BENE_ENROLLMT_REF_YR
ORDER BY BENE_ENROLLMT_REF_YR

/*
## Notes
All 11 annual counts match the original files (2015–2025), with one distinct beneficiary
ID per record within each year. The beneficiary ID and enrollment year combination is
unique, supporting a many-to-one join from prescription events.
*/

-- Query 08: Check missing values in the PDE table using dynamic SQL
EXECUTE IMMEDIATE(
  SELECT CONCAT(
    'SELECT ', 
    STRING_AGG(
      FORMAT(
        "COUNTIF(`%s` IS NULL OR TRIM(`%s`) = '') AS `%s`", 
        column_name, column_name, column_name
      ),
      ', ' ORDER BY ordinal_position
    ),
    ' FROM `YOUR_PROJECT_ID.P5BCV.pde_raw`'
  )
   FROM `YOUR_PROJECT_ID.P5BCV.INFORMATION_SCHEMA.COLUMNS`
   WHERE table_name = 'pde_raw'
);

/*
## Notes
Thirty columns contain no missing values. DSPNSNG_STUS_CD, ADJSTMT_DLTN_CD, NSTD_FRMT_CD,
PRCNG_EXCPTN_CD and SUBMSN_CLR_CD are entirely missing. CTSTRPHC_CVRG_CD is missing in
499,982 records (96.99%). All 36 counts match the original CSV. Preserve source records
and review field definitions before interpreting missing codes.
*/

-- Query 09: Check missing values in the beneficiary table using dynamic SQL
EXECUTE IMMEDIATE(
  SELECT CONCAT(
    'SELECT ', 
    STRING_AGG(
      FORMAT(
        "COUNTIF(`%s` IS NULL OR TRIM(`%s`) = '') AS `%s`", 
        column_name, column_name, column_name
      ),
      ', ' ORDER BY ordinal_position
    ),
    ' FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_raw`'
  )
   FROM `YOUR_PROJECT_ID.P5BCV.INFORMATION_SCHEMA.COLUMNS`
   WHERE table_name = 'beneficiary_raw'
);

/*
## Notes
All 185 missing-value counts match the original files. Thirty-four columns are complete,
28 are entirely missing, and 123 are partially missing. Beneficiary ID, enrollment year,
age, sex, Part D coverage months and dual eligibility months contain no missing values.
Retain raw records and review codebook definitions before interpreting missing enrollment
codes.
*/

-- Query 10: Validate prescription service date range
SELECT
  MIN(SAFE.PARSE_DATE('%d-%b-%Y', SRVC_DT)) AS earliest_date,
  MAX(SAFE.PARSE_DATE('%d-%b-%Y', SRVC_DT)) AS latest_date
FROM`YOUR_PROJECT_ID.P5BCV.pde_raw`

/*
## Notes
Service dates range from 2015-03-08 to 2023-03-03, matching the original PDE file. Use
2016–2022 for full-year comparisons. Query 11 confirms zero date parsing failures.
*/

-- Query 11: Validate service and payment date conversions
SELECT
  COUNTIF(SAFE.PARSE_DATE('%d-%b-%Y', SRVC_DT) IS NULL) AS invalid_service,
  COUNTIF(SAFE.PARSE_DATE('%d-%b-%Y', PD_DT) IS NULL) AS invalid_payment
FROM`YOUR_PROJECT_ID.P5BCV.pde_raw`

/*
## Notes
All 515,520 service dates and payment dates convert successfully to DATE. No missing or
invalid date conversions were found.
*/

-- Query 12: Validate conversion of core prescription numeric fields
SELECT
  COUNTIF(SAFE_CAST(TOT_RX_CST_AMT AS NUMERIC) IS NULL) AS invalid_total_cost,
  COUNTIF(SAFE_CAST(PTNT_PAY_AMT AS NUMERIC) IS NULL) AS invalid_ptp,
  COUNTIF(SAFE_CAST(QTY_DSPNSD_NUM AS NUMERIC) IS NULL) AS invalid_quantity,
  COUNTIF(SAFE_CAST(DAYS_SUPLY_NUM AS INT64) IS NULL) AS invalid_supp_day
FROM`YOUR_PROJECT_ID.P5BCV.pde_raw`

/*
## Notes
All four fields converted successfully for all 515,520 records. NUMERIC preserves decimal
precision for costs and quantity, while INT64 supports whole-number days supplied. Valid
conversion does not establish that values are within reasonable ranges.
*/

-- Query 13: Inspect prescription numeric ranges using a CTE and UNPIVOT
WITH prescription_values AS (
  SELECT
    SAFE_CAST(TOT_RX_CST_AMT AS NUMERIC) AS total_cost,
    SAFE_CAST(PTNT_PAY_AMT AS NUMERIC) AS patient_payment,
    SAFE_CAST(QTY_DSPNSD_NUM AS NUMERIC) AS quantity,
    SAFE_CAST(DAYS_SUPLY_NUM AS NUMERIC) AS days_supplied
  FROM `YOUR_PROJECT_ID.P5BCV.pde_raw`
)

SELECT
  variable,
  MIN(value) AS min_value,
  MAX(value) AS max_value
FROM prescription_values
UNPIVOT (
  value FOR variable IN (
    total_cost,
    patient_payment,
    quantity,
    days_supplied
  )
)
GROUP BY variable;

/*
## Notes
Total cost ranges from $0.13 to $17,392.28; patient payment from $0 to $6,115.53;
quantity from 1 to 120; days supplied from 1 to 90. No negative costs or nonpositive
quantities or days supplied were found. UNPIVOT simplifies repeated range checks and uses
a common NUMERIC type.
*/

-- Query 14: Validate brand and generic codes
SELECT
  BRND_GNRC_CD,
  COUNT(*) AS total_events,
FROM `YOUR_PROJECT_ID.P5BCV.pde_raw`
GROUP BY BRND_GNRC_CD
ORDER BY BRND_GNRC_CD

/*
## Notes
The CMS PDE codebook defines B as brand and G as generic, as reported by the plan. Brand
events total 258,465 and generic events total 257,055. The counts reconcile to all
515,520 PDE records, with no missing or unexpected codes.
*/

-- Query 15: Validate beneficiary numeric ranges and conversions
WITH beneficiary_ranges AS (
  SELECT
    SAFE_CAST(AGE_AT_END_REF_YR AS INT64) AS yrend_age,
    SAFE_CAST(PTD_PLAN_CVRG_MONS AS INT64) AS coverage_months,
    SAFE_CAST(DUAL_ELGBL_MONS AS INT64) AS eligibility_months,
    SAFE_CAST(BENE_ENROLLMT_REF_YR AS INT64) AS bene_years
  FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_raw`
)

SELECT
  variable,
  MIN(value) AS min_value,
  MAX(value) AS max_value,
  COUNTIF(value IS NULL) AS invalid_values
FROM beneficiary_ranges

UNPIVOT INCLUDE NULLS(
  value FOR variable IN (
    yrend_age,
    coverage_months,
    eligibility_months,
    bene_years
  )
)
GROUP BY variable;

/*
## Notes
All four fields converted successfully. Age ranges from 0 to 113, Part D coverage from 0
to 12 months, and enrollment years from 2015 to 2025. Dual eligibility months are zero
for every record, so no comparison by dual eligibility is supported. Preserve these
values and investigate unusual age or coverage entries before interpreting them.
*/

-- Query 16: Create analysis-ready PDE table
CREATE TABLE `YOUR_PROJECT_ID.P5BCV.pde_cleaned` AS
SELECT
  PDE_ID AS prescription_id,
  BENE_ID AS beneficiary_id,
  PROD_SRVC_ID AS drug_product_id,

  SAFE.PARSE_DATE('%d-%b-%Y', SRVC_DT) AS service_date,
  SAFE.PARSE_DATE('%d-%b-%Y', PD_DT) AS payment_date,

  SAFE_CAST(QTY_DSPNSD_NUM AS NUMERIC) AS quantity,
  SAFE_CAST(DAYS_SUPLY_NUM AS INT64) AS days_supplied,
  BRND_GNRC_CD AS brand_generic,
  DRUG_CVRG_STUS_CD AS drug_coverage_status,

  SAFE_CAST(TOT_RX_CST_AMT AS NUMERIC) AS total_cost,
  SAFE_CAST(PTNT_PAY_AMT AS NUMERIC) AS patient_payment,
  SAFE_CAST(OTHR_TROOP_AMT AS NUMERIC) AS other_troop_payment,
  SAFE_CAST(LICS_AMT AS NUMERIC) AS low_income_subsidy,
  SAFE_CAST(PLRO_AMT AS NUMERIC) AS other_payer_reduction,
  SAFE_CAST(CVRD_D_PLAN_PD_AMT AS NUMERIC) AS covered_plan_payment,
  SAFE_CAST(NCVRD_PLAN_PD_AMT AS NUMERIC) AS noncovered_plan_payment,
  SAFE_CAST(GDC_BLW_OOPT_AMT AS NUMERIC) AS gross_cost_below_threshold,
  SAFE_CAST(GDC_ABV_OOPT_AMT AS NUMERIC) AS gross_cost_above_threshold,
  SAFE_CAST(RPTD_GAP_DSCNT_NUM AS NUMERIC) AS coverage_gap_discount

FROM `YOUR_PROJECT_ID.P5BCV.pde_raw`;

/*
## Notes
PDE cleaned table created successfully. The query selects 19 relevant fields, preserves
IDs as strings and converts dates and numeric amounts. Additional payment components
support reconciliation. Raw data remains unchanged. Queries 18–20 validate counts, keys
and selected fields.
*/

-- Query 17: Create analysis-ready beneficiary table
CREATE TABLE `YOUR_PROJECT_ID.P5BCV.beneficiary_cleaned` AS
SELECT
  BENE_ID AS beneficiary_id,
  SAFE_CAST(BENE_ENROLLMT_REF_YR AS INT64) AS enrollment_year,
  SAFE_CAST(AGE_AT_END_REF_YR AS INT64) AS age,
  SEX_IDENT_CD AS sex_code,
  BENE_RACE_CD AS race_code,
  ENTLMT_RSN_CURR AS entitlement_reason,
  SAFE_CAST(PTD_PLAN_CVRG_MONS AS INT64) AS coverage_months,
  SAFE_CAST(DUAL_ELGBL_MONS AS INT64) AS dual_eligibility_months
FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_raw`;

/*
## Notes
Beneficiary cleaned table created successfully with eight selected fields. Beneficiary ID
and enrollment year support the annual join. Age, coverage and eligibility months use
INT64. Original records remain available in the raw table. Queries 18–20 validate counts,
keys and selected fields.
*/

-- Query 18: Validate cleaned record counts and unique keys
SELECT
  'pde_cleaned' AS table_name,
  COUNT(*) AS total_records,
  COUNT(DISTINCT prescription_id) AS unique_records
FROM `YOUR_PROJECT_ID.P5BCV.pde_cleaned`

UNION ALL

SELECT
  'beneficiary_cleaned' AS table_name,
  COUNT(*) AS total_records,
  COUNT(DISTINCT CONCAT(beneficiary_id, '|', CAST(enrollment_year AS STRING))) AS unique_records
FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_cleaned`;

/*
## Notes
All 515,520 prescription IDs and all 86,917 beneficiary-year keys remain unique. Both row
counts match the raw tables. No record-count differences or duplicate keys were
introduced during transformation.
*/

-- Query 19: Check missing values in cleaned PDE table
EXECUTE IMMEDIATE (
  SELECT CONCAT(
    'SELECT ',
    STRING_AGG(
      FORMAT(
        "COUNTIF(`%s` IS NULL OR TRIM(CAST(`%s` AS STRING)) = '') AS `%s`",
        column_name, column_name, column_name
      ),
      ', ' ORDER BY ordinal_position
    ),
    ' FROM `YOUR_PROJECT_ID.P5BCV.pde_cleaned`'
  )
  FROM `YOUR_PROJECT_ID.P5BCV.INFORMATION_SCHEMA.COLUMNS`
  WHERE table_name = 'pde_cleaned'
);

/*
## Notes
All 19 cleaned PDE fields contain zero NULL or blank values. No missing values were
introduced by type conversion, including the additional payment fields. No missing-value
updates are necessary.
*/

-- Query 20: Check missing values in cleaned beneficiary table
EXECUTE IMMEDIATE (
  SELECT CONCAT(
    'SELECT ',
    STRING_AGG(
      FORMAT(
        "COUNTIF(`%s` IS NULL OR TRIM(CAST(`%s` AS STRING)) = '') AS `%s`",
        column_name, column_name, column_name
      ),
      ', ' ORDER BY ordinal_position
    ),
    ' FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_cleaned`'
  )
  FROM `YOUR_PROJECT_ID.P5BCV.INFORMATION_SCHEMA.COLUMNS`
  WHERE table_name = 'beneficiary_cleaned'
);

/*
## Notes
All eight cleaned beneficiary fields contain zero NULL or blank values. No missing-value
updates are necessary.
*/

-- Query 21: Validate prescription-to-beneficiary join
WITH joined_records AS (
  SELECT
    p.prescription_id,
    b.beneficiary_id AS matched_beneficiary
  FROM `YOUR_PROJECT_ID.P5BCV.pde_cleaned` AS p
  LEFT JOIN `YOUR_PROJECT_ID.P5BCV.beneficiary_cleaned` AS b
    ON p.beneficiary_id = b.beneficiary_id
    AND EXTRACT(YEAR FROM p.service_date) = b.enrollment_year
)
SELECT
  COUNT(*) AS total_records,
  COUNT(DISTINCT prescription_id) AS unique_prescriptions,
  COUNTIF(matched_beneficiary IS NOT NULL) AS matched_records,
  COUNTIF(matched_beneficiary IS NULL) AS unmatched_records
FROM joined_records;

/*
## Notes
All prescriptions matched a beneficiary-year record. The join preserved every
prescription without duplicates or unmatched records. Matching by ID and year prevents
incorrect cross-year matches.
*/

-- Query 22: Create the joined pharmacy analysis table
CREATE TABLE `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis` AS

SELECT
  p.*,
  b.enrollment_year,
  b.age,
  b.sex_code,
  b.race_code,
  b.entitlement_reason,
  b.coverage_months,
  b.dual_eligibility_months
FROM `YOUR_PROJECT_ID.P5BCV.pde_cleaned` AS p
LEFT JOIN `YOUR_PROJECT_ID.P5BCV.beneficiary_cleaned` AS b
  ON p.beneficiary_id = b.beneficiary_id
  AND EXTRACT(YEAR FROM p.service_date) = b.enrollment_year;

/*
## Notes
Created the analysis table using the validated beneficiary-year join. Preserved all
prescription fields and added relevant beneficiary characteristics. Raw and cleaned
tables remain unchanged.
*/

-- Query 23: Reconcile raw, cleaned and joined prescription totals
SELECT
  'Raw' AS table_name,
  COUNT(*) AS total_records,
  COUNT(DISTINCT PDE_ID) AS unique_prescriptions,
  SUM(CAST(TOT_RX_CST_AMT AS NUMERIC)) AS total_spending,
  SUM(CAST(PTNT_PAY_AMT AS NUMERIC)) AS patient_spending
FROM `YOUR_PROJECT_ID.P5BCV.pde_raw`

UNION ALL

SELECT
  'Cleaned',
  COUNT(*),
  COUNT(DISTINCT prescription_id),
  SUM(total_cost),
  SUM(patient_payment)
FROM `YOUR_PROJECT_ID.P5BCV.pde_cleaned`

UNION ALL

SELECT
  'Joined',
  COUNT(*),
  COUNT(DISTINCT prescription_id),
  SUM(total_cost),
  SUM(patient_payment)
FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`;

/*
## Notes
Prescription counts, total spending and patient payments match across all three tables.
Cleaning and joining preserved these source metrics without discrepancies.
*/


-- Query 24: Annual pharmacy utilization and spending trends
WITH annual_data AS (
  SELECT *
  FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`
  WHERE enrollment_year BETWEEN 2016 AND 2022
),

annual_summary AS (
  SELECT
    enrollment_year,
    COUNT(*) AS total_prescriptions,
    COUNT(DISTINCT beneficiary_id) AS unique_bene,
    SUM(total_cost) AS total_spending,
    SUM(patient_payment) AS patient_spending,
    ROUND(AVG(total_cost), 2) AS avg_cost_per_prescription,
    ROUND(AVG(days_supplied), 2) AS avg_days_supplied
  FROM annual_data
  GROUP BY enrollment_year
),

annual_comparison AS (
  SELECT *,
    LAG(total_spending) OVER (
      ORDER BY enrollment_year
    ) AS previous_year_spending
  FROM annual_summary
)

SELECT *,
  ROUND(
    SAFE_DIVIDE(
      total_spending - previous_year_spending,
      previous_year_spending
    ) * 100, 2
  ) AS yoy_spending_growth
FROM annual_comparison
ORDER BY enrollment_year;

/*
## Notes
Three chained CTEs filter full calendar years, calculate annual metrics and retrieve
previous-year spending. Spending and prescription volume increased each year while
average cost per prescription remained relatively stable. The first year has no
comparison value.
*/



-- Query 25: Compare brand and generic prescription utilization and costs
WITH drug_type_data AS (
  SELECT *
  FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`
  WHERE enrollment_year BETWEEN 2016 AND 2022
),

drug_type_summary AS (
  SELECT
    brand_generic,
    COUNT(*) AS prescription_volume,
    COUNT(DISTINCT beneficiary_id) AS unique_bene,
    SUM(total_cost) AS total_spending,
    SUM(patient_payment) AS patient_spending,
    ROUND(AVG(total_cost), 2) AS avg_cost_per_prescription,
    ROUND(AVG(patient_payment), 2) AS avg_patient_payment
  FROM drug_type_data
  GROUP BY brand_generic
),

drug_type_comparison AS (
  SELECT *,
    SUM(total_spending) OVER () AS combined_spending
  FROM drug_type_summary
)

SELECT *,
  ROUND(
    SAFE_DIVIDE(total_spending,combined_spending) * 100, 2) AS spending_percentage
FROM drug_type_comparison
ORDER BY total_spending DESC;

/*
## Notes
Brand and generic prescriptions have nearly equal volume, spending and average cost. SUM
OVER calculates the combined spending denominator without removing category rows.
Prescription counts, gross spending and patient payments reconcile with annual totals
from Query 24. Beneficiary counts overlap across categories and must not be added.
*/


-- Query 26: Rank drug products and calculate cumulative spending
WITH drug_product_data AS (
  SELECT *
  FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`
  WHERE enrollment_year BETWEEN 2016 AND 2022
),

drug_product_summary AS (
  SELECT
    drug_product_id,
    COUNT(*) AS prescription_volume,
    COUNT(DISTINCT beneficiary_id) AS unique_bene,
    SUM(total_cost) AS total_spending,
    SUM(patient_payment) AS patient_spending,
    ROUND(AVG(total_cost), 2) AS avg_cost_per_prescription,
    ROUND(AVG(patient_payment), 2) AS avg_patient_payment
  FROM drug_product_data
  GROUP BY drug_product_id
),

drug_product_ranking AS (
  SELECT *,
    RANK() OVER (
      ORDER BY total_spending DESC
    ) AS spending_rank,

    SUM(total_spending) OVER () AS combined_spending,

    SUM(total_spending) OVER (
      ORDER BY total_spending DESC, drug_product_id
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_spending

  FROM drug_product_summary
)

SELECT *,
  ROUND(
    SAFE_DIVIDE(total_spending, combined_spending) * 100, 2
  ) AS spending_percentage,

  ROUND(
    SAFE_DIVIDE(cumulative_spending, combined_spending) * 100, 2
  ) AS cumulative_percentage

FROM drug_product_ranking
ORDER BY spending_rank, drug_product_id
LIMIT 20;

/*
## Notes
Ranked products by gross spending and calculated each product's share and cumulative
share. The top 20 account for 40.32% of overall spending. The combined denominator
matches Query 24. Product IDs are retained as text to preserve leading zeros.
*/

-- Query 27a: Volume-cost decomposition (initial execution)
WITH annual_data AS (
  SELECT *
  FROM YOUR_PROJECT_ID.P5BCV.pharmacy_analysis
  WHERE enrollment_year BETWEEN 2016 AND 2022
),

annual_summary AS (
  SELECT
    enrollment_year,
    COUNT(*) AS total_prescriptions,
    SUM(total_cost) AS total_spending,
    AVG(total_cost) AS avg_cost_per_prescription
  FROM annual_data
  GROUP BY enrollment_year
),

annual_comparison AS (
  SELECT *,
    LAG(total_spending) OVER (
      ORDER BY enrollment_year
    ) AS previous_year_spending,
    LAG(total_prescriptions) OVER (
      ORDER BY enrollment_year
    ) AS previous_year_prescriptions,
    LAG(avg_cost_per_prescription) OVER(
      ORDER BY enrollment_year
    ) AS previous_year_avg_cost,
  FROM annual_summary
)

SELECT *,
  ROUND(
    SAFE_DIVIDE(
      total_spending - previous_year_spending,
      previous_year_spending
    ) * 100, 2
  ) AS yoy_spending_growth,
  ROUND(
    (avg_cost_per_prescription - previous_year_avg_cost) * total_prescriptions, 2
  ) AS cost_effect,
  ROUND (total_spending - previous_year_spending, 2) AS spending_change,
  ROUND(total_prescriptions - previous_year_prescriptions) * previous_year_avg_cost, 2 AS volume_effect,

FROM annual_comparison
ORDER BY enrollment_year;

/*
## Notes
Initial query executed but the misplaced closing parenthesis and comma created an unnamed
volume calculation and a constant 2 labeled volume_effect. Correct the ROUND expression
and rerun before using the decomposition in reporting.
*/


-- Query 27b: Volume-cost decomposition (corrected execution)
WITH annual_data AS (
  SELECT *
  FROM YOUR_PROJECT_ID.P5BCV.pharmacy_analysis
  WHERE enrollment_year BETWEEN 2016 AND 2022
),

annual_summary AS (
  SELECT
    enrollment_year,
    COUNT(*) AS total_prescriptions,
    SUM(total_cost) AS total_spending,
    AVG(total_cost) AS avg_cost_per_prescription
  FROM annual_data
  GROUP BY enrollment_year
),

annual_comparison AS (
  SELECT *,
    LAG(total_spending) OVER (
      ORDER BY enrollment_year
    ) AS previous_year_spending,
    LAG(total_prescriptions) OVER (
      ORDER BY enrollment_year
    ) AS previous_year_prescriptions,
    LAG(avg_cost_per_prescription) OVER(
      ORDER BY enrollment_year
    ) AS previous_year_avg_cost,
  FROM annual_summary
)

SELECT *,
  ROUND(
    SAFE_DIVIDE(
      total_spending - previous_year_spending,
      previous_year_spending
    ) * 100, 2
  ) AS yoy_spending_growth,
  ROUND(
    (avg_cost_per_prescription - previous_year_avg_cost) * total_prescriptions, 2
  ) AS cost_effect,
  ROUND (total_spending - previous_year_spending, 2) AS spending_change,
  ROUND(
    (total_prescriptions - previous_year_prescriptions) * previous_year_avg_cost, 2 
  ) AS volume_effect,

FROM annual_comparison
ORDER BY enrollment_year;

/*
## Notes
Corrected the volume effect calculation. The volume and cost effects reconcile exactly to
the spending change for every comparison year. Rising prescription volume contributes
more to spending growth than changes in average cost per fill. The first year has no
prior-year comparison.
*/


-- Query 28: Compare prescription utilization by age and coverage exposure
WITH beneficiary_prescriptions AS (
  SELECT
    beneficiary_id,
    enrollment_year,
    COUNT(*) AS total_prescriptions,
    SUM(total_cost) AS total_spending
  FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`
  WHERE enrollment_year BETWEEN 2016 AND 2022
  GROUP BY beneficiary_id, enrollment_year
),

beneficiary_groups AS (
  SELECT
    b.beneficiary_id,
    b.enrollment_year,
    b.coverage_months,
    CASE
      WHEN b.age < 65 THEN 'Under 65'
      WHEN b.age <= 74 THEN '65-74'
      WHEN b.age <= 84 THEN '75-84'
      ELSE '85+'
    END AS age_group,
    COALESCE(p.total_prescriptions, 0) AS total_prescriptions,
    COALESCE(p.total_spending, 0) AS total_spending
  FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_cleaned` AS b
  LEFT JOIN beneficiary_prescriptions AS p
    ON b.beneficiary_id = p.beneficiary_id
    AND b.enrollment_year = p.enrollment_year
  WHERE b.enrollment_year BETWEEN 2016 AND 2022
)

SELECT
  age_group,
  COUNT(*) AS beneficiary_years,
  COUNTIF(total_prescriptions > 0) AS beneficiary_years_with_prescriptions,
  SUM(total_prescriptions) AS prescription_volume,
  SUM(total_spending) AS total_spending,
  SUM(coverage_months) AS total_coverage_months,
  SUM(
    CASE WHEN coverage_months = 0
      THEN total_prescriptions ELSE 0 END
  ) AS prescriptions_without_annual_coverage,
  ROUND(
    SAFE_DIVIDE(
      SUM(CASE WHEN coverage_months > 0
        THEN total_prescriptions ELSE 0 END),
      SUM(coverage_months)
    ), 2
  ) AS prescriptions_per_covered_month
FROM beneficiary_groups
GROUP BY age_group
ORDER BY age_group;

/*
## Notes
Aggregated prescriptions by beneficiary-year before joining to enrollment records.
Retained beneficiary-years without prescriptions and normalized utilization by recorded
coverage months. No prescriptions matched zero-coverage beneficiary-years. Prescription
counts and spending reconcile with Query 24. Utilization per covered month increases with
age group.
*/

-- Query 29: Compare patient payments by age and drug type
WITH affordability_data AS (
  SELECT
    brand_generic,
    CASE
      WHEN age < 65 THEN 'Under 65'
      WHEN age <= 74 THEN '65-74'
      WHEN age <= 84 THEN '75-84'
      ELSE '85+'
    END AS age_group,
    total_cost,
    patient_payment
  FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`
  WHERE enrollment_year BETWEEN 2016 AND 2022
)

SELECT
  age_group,
  brand_generic,
  COUNT(*) AS prescription_volume,
  SUM(total_cost) AS total_spending,
  SUM(patient_payment) AS patient_spending,
  ROUND(AVG(patient_payment), 2) AS avg_patient_payment,
  ROUND(
    SAFE_DIVIDE(SUM(patient_payment), SUM(total_cost)) * 100, 2
  ) AS patient_spending_percentage,
  ROUND(
    SAFE_DIVIDE(COUNTIF(patient_payment = 0), COUNT(*)) * 100, 2
  ) AS zero_payment_percentage
FROM affordability_data
GROUP BY age_group, brand_generic
ORDER BY age_group, brand_generic;

/*
## Notes
Compared average patient payment, share of gross cost and zero-payment frequency across
age and drug types. The 85+ group has the highest average payment per prescription for
both types. Prescription counts, gross spending and patient payments reconcile with Query
24. These metrics describe payments, not affordability or access directly.
*/

-- Query 30: Create executive reporting table
CREATE TABLE `YOUR_PROJECT_ID.P5BCV.dashboard_overview` AS

WITH reporting_data AS (
  SELECT *
  FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`
  WHERE enrollment_year BETWEEN 2016 AND 2022
),

reporting_summary AS (
  SELECT
    enrollment_year,
    CASE
      WHEN GROUPING(enrollment_year) = 1 THEN 'Full Period'
      ELSE 'Annual'
    END AS period_type,
    COUNT(*) AS prescription_volume,
    COUNT(DISTINCT beneficiary_id) AS unique_beneficiaries,
    SUM(total_cost) AS total_spending,
    SUM(patient_payment) AS patient_spending,
    ROUND(AVG(total_cost), 2) AS avg_cost_per_prescription
  FROM reporting_data
  GROUP BY GROUPING SETS (
    (enrollment_year),
    ()
  )
)

SELECT *
FROM reporting_summary;

/*
## Notes
Created the executive reporting table for complete years 2016–2022. GROUPING SETS
calculates annual and full-period metrics separately, preventing double-counting of
beneficiaries across years. Query 31 confirms the reporting totals.
*/

-- Query 31: Inspect executive reporting metrics
SELECT *
FROM `YOUR_PROJECT_ID.P5BCV.dashboard_overview`
ORDER BY period_type, enrollment_year;

/*
## Notes
All eight reporting rows match the annual SQL results. The full period contains 466,702
prescriptions and 7,202 distinct beneficiaries. Gross spending, patient payments and
average cost per prescription reconcile with the previous analysis. Annual beneficiary
counts must not be added together.
*/

-- Query 32: Create medication reporting data
CREATE TABLE `YOUR_PROJECT_ID.P5BCV.dashboard_medication` AS

SELECT
  enrollment_year,
  drug_product_id,
  brand_generic,
  COUNT(*) AS prescription_volume,
  SUM(total_cost) AS total_spending,
  SUM(patient_payment) AS patient_spending,
  SUM(days_supplied) AS total_days_supplied
FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`
WHERE enrollment_year BETWEEN 2016 AND 2022
GROUP BY enrollment_year, drug_product_id, brand_generic;

/*
## Notes
Created a medication reporting table grouped by year, product ID and drug type. Additive
counts and totals support filtering and weighted averages without exposing individual
beneficiary records. Query 33 confirms the totals.
*/

-- Query 33: Reconcile medication reporting totals
SELECT
  COUNT(DISTINCT drug_product_id) AS unique_products,
  SUM(prescription_volume) AS total_prescriptions,
  SUM(total_spending) AS total_spending,
  SUM(patient_spending) AS patient_spending,
  ROUND(
    SAFE_DIVIDE(SUM(total_spending), SUM(prescription_volume)), 2
  ) AS avg_cost_per_prescription
FROM `YOUR_PROJECT_ID.P5BCV.dashboard_medication`;

/*
## Notes
The table contains 14,095 distinct product IDs. Prescription volume, gross spending,
patient payments and weighted average cost reconcile with the executive reporting table.
*/

-- Query 34: Create beneficiary utilization reporting data
CREATE TABLE `YOUR_PROJECT_ID.P5BCV.dashboard_beneficiary` AS

WITH prescription_summary AS (
  SELECT
    beneficiary_id,
    enrollment_year,
    COUNT(*) AS prescription_volume,
    SUM(total_cost) AS total_spending,
    SUM(patient_payment) AS patient_spending
  FROM `YOUR_PROJECT_ID.P5BCV.pharmacy_analysis`
  WHERE enrollment_year BETWEEN 2016 AND 2022
  GROUP BY beneficiary_id, enrollment_year
),

beneficiary_groups AS (
  SELECT
    b.enrollment_year,
    CASE
      WHEN b.age < 65 THEN 'Under 65'
      WHEN b.age <= 74 THEN '65-74'
      WHEN b.age <= 84 THEN '75-84'
      ELSE '85+'
    END AS age_group,
    CASE
      WHEN b.coverage_months = 0 THEN 'No Coverage'
      WHEN b.coverage_months < 12 THEN 'Partial Year'
      ELSE 'Full Year'
    END AS coverage_group,
    b.coverage_months,
    COALESCE(p.prescription_volume, 0) AS prescription_volume,
    COALESCE(p.total_spending, 0) AS total_spending,
    COALESCE(p.patient_spending, 0) AS patient_spending
  FROM `YOUR_PROJECT_ID.P5BCV.beneficiary_cleaned` AS b
  LEFT JOIN prescription_summary AS p
    ON b.beneficiary_id = p.beneficiary_id
    AND b.enrollment_year = p.enrollment_year
  WHERE b.enrollment_year BETWEEN 2016 AND 2022
)

SELECT
  enrollment_year,
  age_group,
  coverage_group,
  COUNT(*) AS beneficiary_years,
  COUNTIF(prescription_volume > 0) AS beneficiary_years_with_prescriptions,
  SUM(coverage_months) AS total_coverage_months,
  SUM(prescription_volume) AS prescription_volume,
  SUM(total_spending) AS total_spending,
  SUM(patient_spending) AS patient_spending
FROM beneficiary_groups
GROUP BY enrollment_year, age_group, coverage_group;

/*
## Notes
Created the beneficiary reporting table at the year, age group and coverage group level.
Aggregating prescriptions before the LEFT JOIN preserves beneficiary-year denominators
and coverage months. Query 35 confirms the totals.
*/

-- Query 35: Reconcile beneficiary reporting totals
SELECT
  SUM(beneficiary_years) AS beneficiary_years,
  SUM(beneficiary_years_with_prescriptions) AS beneficiary_years_with_prescriptions,
  SUM(total_coverage_months) AS total_coverage_months,
  SUM(prescription_volume) AS total_prescriptions,
  SUM(total_spending) AS total_spending,
  SUM(patient_spending) AS patient_spending
FROM `YOUR_PROJECT_ID.P5BCV.dashboard_beneficiary`;

/*
## Notes
All six totals reconcile with earlier SQL results. The reporting table preserves
beneficiary-year counts, annual coverage months, prescription volume and financial
totals.
*/

-- Query 36: Create ranked medication reporting data
CREATE TABLE `YOUR_PROJECT_ID.P5BCV.dashboard_concentration` AS

WITH product_summary AS (
  SELECT
    drug_product_id,
    SUM(prescription_volume) AS prescription_volume,
    SUM(total_spending) AS total_spending
  FROM `YOUR_PROJECT_ID.P5BCV.dashboard_medication`
  GROUP BY drug_product_id
),

product_ranking AS (
  SELECT *,
    ROW_NUMBER() OVER (
      ORDER BY total_spending DESC, drug_product_id
    ) AS spending_rank,
    SUM(total_spending) OVER () AS combined_spending,
    SUM(total_spending) OVER (
      ORDER BY total_spending DESC, drug_product_id
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_spending
  FROM product_summary
)

SELECT *,
  ROUND(
    SAFE_DIVIDE(total_spending, combined_spending) * 100, 2
  ) AS spending_percentage,
  ROUND(
    SAFE_DIVIDE(cumulative_spending, combined_spending) * 100, 2
  ) AS cumulative_percentage
FROM product_ranking;

/*
## Notes
Created a fixed-period concentration table with one row per product. ROW_NUMBER assigns
unique ranks; running SUM calculates cumulative spending against total spending across
all products. Query 37 confirms the totals.
*/

-- Query 37: Validate spending concentration
SELECT
  COUNT(*) AS total_products,
  COUNT(DISTINCT spending_rank) AS unique_ranks,
  SUM(prescription_volume) AS total_prescriptions,
  SUM(total_spending) AS total_spending,
  MAX(cumulative_percentage) AS final_cumulative_percentage,
  MAX(
    CASE
      WHEN spending_rank = 20 THEN cumulative_percentage
    END
  ) AS top_20_spending_percentage
FROM `YOUR_PROJECT_ID.P5BCV.dashboard_concentration`;

/*
## Notes
All 14,095 products have unique ranks. Volume and spending reconcile with earlier
results. Cumulative spending reaches 100%, and the top 20 products account for 40.32% of
gross spending.
*/
 
/*
## Final dataset and validation
Final joined table: YOUR_PROJECT_ID.P5BCV.pharmacy_analysis.
All 515,520 prescriptions matched one beneficiary-year; gross spending
and patient payments reconcile across raw, cleaned and joined tables.
Keep beneficiary_cleaned for enrollment denominators. Full-year reporting
uses 2016–2022 and the four validated aggregate dashboard tables.

A separate executed Python source audit found no negative monetary values,
nonpositive quantities or days supplied, or patient payments above total cost.
The tested payment components reconcile to total cost. The two gross-cost
threshold fields fail the per-event sum check on 500,205 records; retain
their source values and exclude them from threshold-based reporting.
No further SQL changes were executed. See the Python validation records.
*/
