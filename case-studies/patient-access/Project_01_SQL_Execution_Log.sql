-- Project 01: Patient Access & Healthcare Operations
-- SQL execution log | BigQuery (GoogleSQL)
-- Analyst: Alanna Thornton
-- Dialect: GoogleSQL (BigQuery)
-- Source: Kaggle, Medical Appointment No Shows (KaggleV2-May-2016.csv)
-- Raw table: YOUR_PROJECT_ID.P1MANS.MANS

-- 01. Preview records
SELECT *
FROM `YOUR_PROJECT_ID.P1MANS.MANS`
LIMIT 10;

-- 02. Count records
-- Result: 110,527 rows.
SELECT COUNT(*) AS total_appointments
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 03. Check unique appointment IDs
-- Result: 110,527 unique appointments.
SELECT COUNT(DISTINCT AppointmentID) AS unique_appointments
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 04. Count unique patients
-- Result: 62,299 unique patients.
SELECT COUNT(DISTINCT PatientId) AS unique_patients
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 05. Inspect attendance status
-- Result: FALSE = 88,208; TRUE = 22,319.
SELECT
  `No-show`,
  COUNT(*) AS appointment_count
FROM `YOUR_PROJECT_ID.P1MANS.MANS`
GROUP BY `No-show`;

-- 06. Inspect schema (BigQuery Schema tab)
-- PatientId: FLOAT64; AppointmentID and Age: INT64.
-- ScheduledDay and AppointmentDay: TIMESTAMP.
-- Gender and Neighbourhood: STRING.
-- Scholarship, Hipertension, Diabetes, Alcoholism, Handcap and SMS_received: INT64.
-- No-show: BOOL. All fields are nullable.

-- 07. Check missing values across all columns
-- Experiment: dynamic SQL replaces individual COUNTIF statements.
-- Result: 0 missing values in all 14 columns.
EXECUTE IMMEDIATE (
  SELECT CONCAT(
    'SELECT ',
    STRING_AGG(
      FORMAT('COUNTIF(`%s` IS NULL) AS `%s`', column_name, column_name),
      ', ' ORDER BY ordinal_position
    ),
    ' FROM `YOUR_PROJECT_ID.P1MANS.MANS`'
  )
  FROM `YOUR_PROJECT_ID.P1MANS.INFORMATION_SCHEMA.COLUMNS`
  WHERE table_name = 'MANS'
);

-- 08. Check age range
-- Result: minimum = -1; maximum = 115.
SELECT
  MIN(Age) AS min_age,
  MAX(Age) AS max_age
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 09. Count negative ages
-- Result: 1 record.
SELECT COUNTIF(Age < 0) AS invalid_ages
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 10. Inspect the appointment with a negative age
-- Result: one record with age -1.
SELECT *
FROM `YOUR_PROJECT_ID.P1MANS.MANS`
WHERE Age < 0;

-- 11. Investigate the affected patient's appointment history
-- Result: one appointment (age -1); no valid age available for this patient.
SELECT PatientId, AppointmentID, Age, AppointmentDay
FROM `YOUR_PROJECT_ID.P1MANS.MANS`
WHERE PatientId IN (
  SELECT PatientId
  FROM `YOUR_PROJECT_ID.P1MANS.MANS`
  WHERE Age < 0
);

-- Set negative Age to NULL.
-- Valid age unavailable; retain the appointment.
-- Rename Hipertension to Hypertension; Scholarship to BolsaFamilia;
-- Handcap to Handicap; No-show to NoShow; SMS_received to SMSReceived;
-- Neighbourhood to Neighborhood. Raw table unchanged.
-- ScheduledDay to ScheduledOn (TIMESTAMP).

-- 12. Preview booking and appointment dates
SELECT
  DATE(ScheduledDay) AS scheduled_date,
  DATE(AppointmentDay) AS appointment_date
FROM `YOUR_PROJECT_ID.P1MANS.MANS`
LIMIT 10;

-- 13. Check appointment date order
-- Flag bookings after the appointment date; same-day bookings are valid.
-- Result: 5 records.
SELECT COUNTIF(DATE(ScheduledDay) > DATE(AppointmentDay)) AS invalid_appt_dates
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 14. Inspect inconsistent appointment dates
SELECT ScheduledDay, AppointmentID, `No-show`, AppointmentDay
FROM `YOUR_PROJECT_ID.P1MANS.MANS`
WHERE DATE(ScheduledDay) > DATE(AppointmentDay);
-- Result: all 5 records are no-shows; 4 bookings are 1 day late and 1 is 6 days late.
-- Retain all 5 appointments and original timestamps.
-- Flag invalid dates; set lead time to NULL.
-- Possible retrospective data entry; unverified.

-- 15. Validate Scholarship values
-- Result: 0 and 1.
SELECT DISTINCT Scholarship AS unique_scholarship
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 16. Validate remaining categorical values with dynamic SQL
-- Gender: F, M. Hipertension, Diabetes, Alcoholism and SMS_received: 0, 1.
-- Handcap: 0, 1, 2, 3, 4; severity unknown.
EXECUTE IMMEDIATE (
  SELECT CONCAT(
    'SELECT ',
    STRING_AGG(
      FORMAT('ARRAY_AGG(DISTINCT `%s`) AS `%s`', column_name, column_name),
      ', ' ORDER BY ordinal_position
    ),
    ' FROM `YOUR_PROJECT_ID.P1MANS.MANS`'
  )
  FROM `YOUR_PROJECT_ID.P1MANS.INFORMATION_SCHEMA.COLUMNS`
  WHERE table_name = 'MANS'
    AND column_name IN ('Hipertension', 'Diabetes', 'Alcoholism', 'Handcap', 'SMS_received', 'Gender')
);

-- 17. Examine handicap categories
-- Result: 0 = 108,286; 1 = 2,042; 2 = 183; 3 = 13; 4 = 3.
SELECT
  Handcap,
  COUNT(*) AS handicap_appointments
FROM `YOUR_PROJECT_ID.P1MANS.MANS`
GROUP BY Handcap
ORDER BY Handcap ASC;
-- Retain 0 and 1; set values 2–4 to NULL (199 records).
-- Data dictionary defines Handcap as Boolean.
-- Community comment flagged the discrepancy; not authoritative.
-- Correct values unknown; no imputation.
-- Retain all appointments and raw values.
-- Dictionary: Neighbourhood = appointment location; SMS_received = message sent.
-- Reminder frequency, timing and condition severity unknown.

-- 18. Check fractional patient IDs
-- Result: 0 fractional IDs.
SELECT COUNTIF(PatientId != TRUNC(PatientId)) AS fractional_ids
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 19. Check patient ID range
-- Result: minimum = 39217.84439; maximum = 9.99981631772427E14.
-- Minimum conflicts with Query 18.
SELECT
  MIN(PatientId) AS min_pt_ID,
  MAX(PatientId) AS max_pt_ID
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 20. Inspect the smallest patient IDs
-- Result: 5 of 10 displayed IDs are fractional.
SELECT
  PatientId,
  TRUNC(PatientId) AS truncated_id
FROM `YOUR_PROJECT_ID.P1MANS.MANS`
ORDER BY PatientId ASC
LIMIT 10;

-- 21. Recheck fractional patient IDs
-- Corrected result: 5 fractional IDs (see Query 18).
SELECT COUNTIF(PatientId != TRUNC(PatientId)) AS fractional_ids
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 22. Validate patient ID conversion to STRING
-- Result: 62,299 unique IDs; distinct count unchanged.
-- Retain all IDs, including 5 fractional IDs.
SELECT COUNT(DISTINCT CAST(PatientId AS STRING)) AS unique_ids
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 23. Check appointment time availability
-- Result: 00:00:00 only; actual times unavailable.
SELECT DISTINCT TIME(AppointmentDay) AS appointment_time
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 24. Check appointment date coverage
-- Result: 2016-04-29 to 2016-06-08 (41 calendar days inclusive).
SELECT
  MIN(DATE(AppointmentDay)) AS min_appt,
  MAX(DATE(AppointmentDay)) AS max_appt
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 25. Create cleaned table
CREATE TABLE `YOUR_PROJECT_ID.P1MANS.MANS_cleaned` AS
SELECT
  CAST(PatientId AS STRING) AS PatientID,
  AppointmentID,
  Gender,
  ScheduledDay AS ScheduledOn,
  AppointmentDay,
  CASE
    WHEN Age < 0 THEN NULL
    ELSE Age
  END AS Age,
  Neighbourhood AS Neighborhood,
  Scholarship AS BolsaFamilia,
  Hipertension AS Hypertension,
  Diabetes,
  Alcoholism,
  CASE
    WHEN Handcap > 1 THEN NULL
    ELSE Handcap
  END AS Handicap,
  SMS_received AS SMSReceived,
  `No-show` AS NoShow,
  CASE
    WHEN DATE(AppointmentDay) < DATE(ScheduledDay) THEN NULL
    ELSE DATE_DIFF(DATE(AppointmentDay), DATE(ScheduledDay), DAY)
  END AS LeadTimeDays,
  DATE(ScheduledDay) > DATE(AppointmentDay) AS InvalidAppointmentDate
FROM `YOUR_PROJECT_ID.P1MANS.MANS`;

-- 26. Validate cleaned-table record and identifier counts
-- Result: 110,527 appointments; 110,527 unique appointment IDs; 62,299 unique patient IDs.
SELECT COUNT(*) AS total_appointments
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;

SELECT COUNT(DISTINCT AppointmentID) AS unique_appts
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;

SELECT COUNT(DISTINCT PatientID) AS unique_IDs
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;

-- 27. Validate cleaned missing values
-- Result: Age = 1; Handicap = 199; LeadTimeDays = 5.
SELECT
  COUNTIF(Age IS NULL) AS null_ages,
  COUNTIF(Handicap IS NULL) AS null_handicap,
  COUNTIF(LeadTimeDays IS NULL) AS null_time_days
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;

-- 28. Validate cleaned values and date flag
-- Result: 1 null age, 199 null handicap values, 5 null lead times, 5 flagged dates;
-- 0 negative lead times, 0 handicap values above 1, and 0 negative ages.
SELECT
  COUNTIF(Age IS NULL) AS null_ages,
  COUNTIF(Handicap IS NULL) AS null_handicap,
  COUNTIF(LeadTimeDays IS NULL) AS null_time_days,
  COUNTIF(InvalidAppointmentDate = TRUE) AS invalid_appt_date,
  COUNTIF(LeadTimeDays < 0) AS invalid_lead_days,
  COUNTIF(Handicap > 1) AS invalid_handicap,
  COUNTIF(Age < 0) AS invalid_ages
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;

-- 29. Reconcile cleaned attendance counts
-- Result: FALSE = 88,208; TRUE = 22,319.
SELECT
  NoShow,
  COUNT(*) AS appointment_count
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY NoShow;

-- 30. Calculate overall no-show rate
-- Result: 110,527 appointments; 22,319 missed; 20.19% no-show rate.
SELECT
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rates
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;

-- 31. Examine appointment lead time
-- Result: minimum = 0 days; maximum = 179 days; mean = 10.18425290892306 days.
SELECT
  MIN(LeadTimeDays) AS min_lead,
  MAX(LeadTimeDays) AS max_lead,
  AVG(LeadTimeDays) AS avg_lead
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;

-- 32. Calculate median lead time
-- Result: 4 days.
SELECT DISTINCT
  PERCENTILE_CONT(LeadTimeDays, 0.5) OVER () AS lead_median
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;

-- 33. Calculate no-show rates by lead-time group
-- Group: appointments / missed / no-show rate.
-- Same Day: 38,563 / 1,792 / 4.65%; Short: 32,185 / 7,772 / 24.15%.
-- Moderate: 12,025 / 3,664 / 30.47%; Extended: 17,371 / 5,661 / 32.59%.
-- Long: 10,378 / 3,425 / 33.00%; Unknown: 5 / 5 / 100.00%.
SELECT
  CASE
    WHEN LeadTimeDays IS NULL THEN 'Unknown'
    WHEN LeadTimeDays = 0 THEN 'Same Day'
    WHEN LeadTimeDays <= 7 THEN 'Short'
    WHEN LeadTimeDays <= 14 THEN 'Moderate'
    WHEN LeadTimeDays <= 30 THEN 'Extended'
    ELSE 'Long'
  END AS LeadTimeGroup,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY LeadTimeGroup;

-- 34. Calculate no-show rates by SMS reminder status
-- No SMS: 75,045 appointments; 12,535 missed (16.70%).
-- SMS received: 35,482 appointments; 9,784 missed (27.57%).
SELECT
  SMSReceived,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY SMSReceived;

-- 35. Calculate no-show rates by Bolsa Familia enrollment
-- Not enrolled: 99,666 appointments; 19,741 missed (19.81%).
-- Enrolled: 10,861 appointments; 2,578 missed (23.74%).
SELECT
  BolsaFamilia,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY BolsaFamilia;

-- 36. Compare no-show rates by Bolsa Familia and SMS status
-- Enrollment / SMS: appointments / missed / no-show rate.
-- 0 / 0: 67,689 / 11,141 / 16.46%; 0 / 1: 31,977 / 8,600 / 26.89%.
-- 1 / 0: 7,356 / 1,394 / 18.95%; 1 / 1: 3,505 / 1,184 / 33.78%.
SELECT
  BolsaFamilia,
  SMSReceived,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY BolsaFamilia, SMSReceived;

-- 37. Compare no-show rates by lead-time group and SMS status
-- Group: no SMS appointments / missed / rate; SMS appointments / missed / rate.
-- Same Day: 38,563 / 1,792 / 4.65%; no SMS recipients.
-- Short: 20,637 / 5,028 / 24.36%; 11,548 / 2,744 / 23.76%.
-- Moderate: 5,021 / 1,695 / 33.76%; 7,004 / 1,969 / 28.11%.
-- Extended: 6,851 / 2,526 / 36.87%; 10,520 / 3,135 / 29.80%.
-- Long: 3,968 / 1,489 / 37.53%; 6,410 / 1,936 / 30.20%.
-- Unknown: 5 / 5 / 100.00%; no SMS recipients (invalid dates).
SELECT
  SMSReceived,
  CASE
    WHEN LeadTimeDays IS NULL THEN 'Unknown'
    WHEN LeadTimeDays = 0 THEN 'Same Day'
    WHEN LeadTimeDays <= 7 THEN 'Short'
    WHEN LeadTimeDays <= 14 THEN 'Moderate'
    WHEN LeadTimeDays <= 30 THEN 'Extended'
    ELSE 'Long'
  END AS LeadTimeGroup,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY LeadTimeGroup, SMSReceived;

-- 38. Experiment: calculate previous appointment history with window functions
-- Exclude the current appointment date.
-- Preview: 20 records; earlier appointment counts correct.
-- All previewed previous no-show counts = 0.
-- Display DD/MM/YYYY; sort by original date.
SELECT
  PatientID,
  AppointmentID,
  FORMAT_DATE('%d/%m/%Y', DATE(AppointmentDay)) AS AppointmentDate,
  NoShow,
  COUNT(*) OVER patient_history AS PreviousAppointments,
  COUNTIF(NoShow = TRUE) OVER patient_history AS PreviousNoShows
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
WINDOW patient_history AS (
  PARTITION BY PatientID
  ORDER BY UNIX_DATE(DATE(AppointmentDay))
  RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
)
ORDER BY PatientID, AppointmentDay, AppointmentID
LIMIT 20;

-- 39. Validate previous no-show counts
-- Preview: 20 appointments with prior no-shows.
-- Same-day appointments share prior history.
SELECT
  PatientID,
  AppointmentID,
  FORMAT_DATE('%m/%d/%Y', DATE(AppointmentDay)) AS AppointmentDate,
  NoShow,
  COUNT(*) OVER patient_history AS PreviousAppointments,
  COUNTIF(NoShow = TRUE) OVER patient_history AS PreviousNoShows
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
QUALIFY PreviousNoShows > 0
WINDOW patient_history AS (
  PARTITION BY PatientID
  ORDER BY UNIX_DATE(DATE(AppointmentDay))
  RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
)
ORDER BY PatientID, AppointmentDay, AppointmentID
LIMIT 20;

-- 40. Compare no-show rates by previous attendance history
-- No recorded history: 66,290 appointments; 12,847 missed (19.38%).
-- No previous no-shows: 30,112 appointments; 5,677 missed (18.85%).
-- Previous no-shows: 14,125 appointments; 3,795 missed (26.87%).
-- History includes earlier dates in the dataset only.
WITH appointment_history AS (
  SELECT
    PatientID,
    AppointmentID,
    FORMAT_DATE('%m/%d/%Y', DATE(AppointmentDay)) AS AppointmentDate,
    NoShow,
    COUNT(*) OVER patient_history AS PreviousAppointments,
    COUNTIF(NoShow = TRUE) OVER patient_history AS PreviousNoShows
  FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
  WINDOW patient_history AS (
    PARTITION BY PatientID
    ORDER BY UNIX_DATE(DATE(AppointmentDay))
    RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
  )
)
SELECT
  CASE
    WHEN PreviousAppointments = 0 THEN 'No Recorded History'
    WHEN PreviousNoShows = 0 THEN 'No Previous No-Shows'
    ELSE 'Previous No-Shows'
  END AS HistoryGroup,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM appointment_history
GROUP BY HistoryGroup;

-- 41. Compare no-show rates by previous no-show frequency
-- No recorded history: 66,290 appointments; 12,847 missed (19.38%).
-- No previous no-shows: 30,112 appointments; 5,677 missed (18.85%).
-- One previous no-show: 10,483 appointments; 2,626 missed (25.05%).
-- Two previous no-shows: 2,368 appointments; 661 missed (27.91%).
-- Three or more: 1,274 appointments; 508 missed (39.87%).
WITH appointment_history AS (
  SELECT
    PatientID,
    AppointmentID,
    FORMAT_DATE('%m/%d/%Y', DATE(AppointmentDay)) AS AppointmentDate,
    NoShow,
    COUNT(*) OVER patient_history AS PreviousAppointments,
    COUNTIF(NoShow = TRUE) OVER patient_history AS PreviousNoShows
  FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
  WINDOW patient_history AS (
    PARTITION BY PatientID
    ORDER BY UNIX_DATE(DATE(AppointmentDay))
    RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
  )
)
SELECT
  CASE
    WHEN PreviousAppointments = 0 THEN 'No Recorded History'
    WHEN PreviousNoShows = 0 THEN 'No Previous No-Shows'
    WHEN PreviousNoShows = 1 THEN 'One previous No-Show'
    WHEN PreviousNoShows = 2 THEN 'Two previous No-Shows'
    WHEN PreviousNoShows >= 3 THEN 'Repeated No-Shows'
  END AS HistoryGroup,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM appointment_history
GROUP BY HistoryGroup;

-- 42. Calculate previous no-show percentages
-- Preview: 16 NULL rates; 4 rates of 0%.
-- SAFE_DIVIDE returns NULL for no prior history.
WITH appointment_history AS (
  SELECT
    PatientID,
    AppointmentID,
    FORMAT_DATE('%m/%d/%Y', DATE(AppointmentDay)) AS AppointmentDate,
    NoShow,
    COUNT(*) OVER patient_history AS PreviousAppointments,
    COUNTIF(NoShow = TRUE) OVER patient_history AS PreviousNoShows
  FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
  WINDOW patient_history AS (
    PARTITION BY PatientID
    ORDER BY UNIX_DATE(DATE(AppointmentDay))
    RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
  )
)
SELECT
  PatientID,
  AppointmentID,
  PreviousAppointments,
  PreviousNoShows,
  ROUND(SAFE_DIVIDE(PreviousNoShows, PreviousAppointments) * 100, 2) AS PreviousNoShowRate
FROM appointment_history
LIMIT 20;

-- 43. Validate positive previous no-show percentages
-- Preview: 20 positive rates; 1/4 = 25%, 2/5 = 40%, 1/3 = 33.33%, 1/1 = 100%.
-- Small histories can produce extreme rates.
WITH appointment_history AS (
  SELECT
    PatientID,
    AppointmentID,
    FORMAT_DATE('%m/%d/%Y', DATE(AppointmentDay)) AS AppointmentDate,
    NoShow,
    COUNT(*) OVER patient_history AS PreviousAppointments,
    COUNTIF(NoShow = TRUE) OVER patient_history AS PreviousNoShows
  FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
  WINDOW patient_history AS (
    PARTITION BY PatientID
    ORDER BY UNIX_DATE(DATE(AppointmentDay))
    RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
  )
)
SELECT
  PatientID,
  AppointmentID,
  PreviousAppointments,
  PreviousNoShows,
  ROUND(SAFE_DIVIDE(PreviousNoShows, PreviousAppointments) * 100, 2) AS PreviousNoShowRate
FROM appointment_history
WHERE PreviousNoShows > 0
LIMIT 20;

-- 44. Compare current no-show rates by historical appointment volume and no-show rate
-- History volume / historical rate: appointments / missed / current no-show rate.
-- No recorded history: 66,290 / 12,847 / 19.38%.
-- Limited / consistent: 24,391 / 4,782 / 19.61%.
-- Limited / moderate: 2,530 / 658 / 26.01%; limited / all missed: 5,038 / 1,429 / 28.36%.
-- Moderate / consistent: 4,247 / 781 / 18.39%; moderate / low: 1,156 / 259 / 22.40%.
-- Moderate / moderate: 1,917 / 513 / 26.76%; moderate / high: 761 / 259 / 34.03%.
-- Moderate / all missed: 217 / 109 / 50.23%.
-- Extensive / consistent: 1,474 / 114 / 7.73%; extensive / low: 1,621 / 242 / 14.93%.
-- Extensive / moderate: 616 / 165 / 26.79%; extensive / high: 222 / 119 / 53.60%.
-- Extensive / all missed: 47 / 42 / 89.36%.
-- Total: 110,527 appointments; 22,319 missed. Not distinct patient counts.
WITH appointment_history AS (
  SELECT
    PatientID,
    AppointmentID,
    FORMAT_DATE('%m/%d/%Y', DATE(AppointmentDay)) AS AppointmentDate,
    NoShow,
    COUNT(*) OVER patient_history AS PreviousAppointments,
    COUNTIF(NoShow = TRUE) OVER patient_history AS PreviousNoShows
  FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
  WINDOW patient_history AS (
    PARTITION BY PatientID
    ORDER BY UNIX_DATE(DATE(AppointmentDay))
    RANGE BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
  )
), attendance_rates AS (
  SELECT *,
    SAFE_DIVIDE(PreviousNoShows, PreviousAppointments) * 100 AS PreviousNoShowRate
  FROM appointment_history
)
SELECT
  CASE
    WHEN PreviousAppointments = 0 THEN 'No Recorded History'
    WHEN PreviousAppointments <= 2 THEN 'Limited History'
    WHEN PreviousAppointments <= 5 THEN 'Moderate History'
    ELSE 'Extensive History'
  END AS HistoryVolumeGroup,
  CASE
    WHEN PreviousNoShowRate IS NULL THEN 'No Recorded History'
    WHEN PreviousNoShowRate = 0 THEN 'Consistent Attendance'
    WHEN PreviousNoShowRate <= 25 THEN 'Low NS Rate'
    WHEN PreviousNoShowRate <= 50 THEN 'Moderate NS Rate'
    WHEN PreviousNoShowRate < 100 THEN 'High NS Rate'
    ELSE 'All Previous Appointments Missed'
  END AS HistoryRateGroup,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM attendance_rates
GROUP BY HistoryVolumeGroup, HistoryRateGroup;

-- 45. Compare no-show rates by appointment weekday
-- Weekday: appointments / missed / no-show rate.
-- Monday: 22,715 / 4,690 / 20.65%; Tuesday: 25,640 / 5,152 / 20.09%.
-- Wednesday: 25,867 / 5,093 / 19.69%; Thursday: 17,247 / 3,338 / 19.35%.
-- Friday: 19,019 / 4,037 / 21.23%; Saturday: 39 / 9 / 23.08%.
-- No Sunday records. Saturday rate is based on only 39 appointments.
SELECT
  FORMAT_DATE('%A', DATE(AppointmentDay)) AS AppointmentWeekday,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY AppointmentWeekday;

-- 46. Compare no-show rates by age group
-- Age group: appointments / missed / no-show rate.
-- Children: 21,036 / 4,307 / 20.47%; adolescents: 6,343 / 1,690 / 26.64%.
-- Young adults: 24,246 / 5,814 / 23.98%; middle-aged adults: 44,499 / 8,275 / 18.60%.
-- Older adults: 14,402 / 2,233 / 15.50%; unknown: 1 / 0 / 0.00%.
SELECT
  CASE
    WHEN Age IS NULL THEN 'Unknown'
    WHEN Age <= 12 THEN 'Children'
    WHEN Age <= 17 THEN 'Adolescents'
    WHEN Age <= 34 THEN 'Young Adults'
    WHEN Age <= 64 THEN 'Middle-Aged Adults'
    ELSE 'Older Adults'
  END AS AgeGroup,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND((COUNTIF(NoShow = TRUE) / COUNT(*)) * 100, 2) AS no_show_rate
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY AgeGroup;

-- 47. Experiment: use UNPIVOT to compare demographics and health conditions
-- UNPIVOT converts columns to rows.
-- CAST aligns types; COALESCE retains unknown values.
-- Category: appointments / missed / no-show rate.
-- Alcoholism 0: 107,167 / 21,642 / 20.19%; 1: 3,360 / 677 / 20.15%.
-- Diabetes 0: 102,584 / 20,889 / 20.36%; 1: 7,943 / 1,430 / 18.00%.
-- Gender F: 71,840 / 14,594 / 20.31%; M: 38,687 / 7,725 / 19.97%.
-- Handicap 0: 108,286 / 21,912 / 20.24%; 1: 2,042 / 366 / 17.92%; Unknown: 199 / 41 / 20.60%.
-- Hypertension 0: 88,726 / 18,547 / 20.90%; 1: 21,801 / 3,772 / 17.30%.
-- Per factor: 110,527 appointments; 22,319 missed. Do not sum across factors.
WITH factor_data AS (
  SELECT
    NoShow,
    Gender,
    CAST(Hypertension AS STRING) AS Hypertension,
    CAST(Diabetes AS STRING) AS Diabetes,
    CAST(Alcoholism AS STRING) AS Alcoholism,
    COALESCE(CAST(Handicap AS STRING), 'Unknown') AS Handicap
  FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
)
SELECT
  Factor,
  Category,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND(COUNTIF(NoShow = TRUE) / COUNT(*) * 100, 2) AS no_show_rate
FROM factor_data
UNPIVOT (
  Category FOR Factor IN (
    Gender, Hypertension, Diabetes, Alcoholism, Handicap
  )
)
GROUP BY Factor, Category
ORDER BY Factor, Category;

-- 48. Experiment: use HAVING to filter grouped neighborhood results
-- HAVING filters groups with at least 100 appointments.
-- Exploratory cutoff; top 10 rates.
-- Neighborhood: appointments / missed / no-show rate.
-- SANTOS DUMONT: 1,276 / 369 / 28.92%; SANTA CECÍLIA: 448 / 123 / 27.46%.
-- SANTA CLARA: 506 / 134 / 26.48%; ITARARÉ: 3,514 / 923 / 26.27%.
-- JESUS DE NAZARETH: 2,853 / 696 / 24.40%; HORTO: 175 / 42 / 24.00%.
-- ILHA DO PRÍNCIPE: 2,266 / 532 / 23.48%; CARATOÍRA: 2,565 / 591 / 23.04%.
-- ANDORINHAS: 2,262 / 521 / 23.03%; PRAIA DO SUÁ: 1,288 / 294 / 22.83%.
-- Dictionary: appointment neighborhood, not patient residence.
SELECT
  Neighborhood,
  COUNT(*) AS total_appointments,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  ROUND(COUNTIF(NoShow = TRUE) / COUNT(*) * 100, 2) AS no_show_rate
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
GROUP BY Neighborhood
HAVING COUNT(*) >= 100
ORDER BY no_show_rate DESC
LIMIT 10;

-- 49. Rename Neighborhood to AppointmentLocation
-- Appointment neighborhood; not patient residence or clinic ID.
-- Result: column renamed.
ALTER TABLE `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`
RENAME COLUMN Neighborhood TO AppointmentLocation;

-- 50. Final validation of the cleaned dataset
-- Results: 110,527 appointments; 110,527 unique appointments; 62,299 unique patients.
-- Missed appointments = 22,319; missing appointment locations = 0.
SELECT
  COUNT(*) AS total_appointments,
  COUNT(DISTINCT AppointmentID) AS unique_appointments,
  COUNT(DISTINCT PatientID) AS unique_patients,
  COUNTIF(NoShow = TRUE) AS missed_appointments,
  COUNTIF(AppointmentLocation IS NULL) AS missing_locations
FROM `YOUR_PROJECT_ID.P1MANS.MANS_cleaned`;
