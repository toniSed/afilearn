-- Phase 6: Standardise imd_band formatting in the curated table

-- 1. Check how many records have the inconsistent value before cleaning
SELECT
    imd_band,
    COUNT(*) AS record_count
FROM student_enrolment
WHERE imd_band = '10-20'
GROUP BY imd_band;

-- 2. Standardise the value in the curated/final table
UPDATE student_enrolment
SET imd_band = '10-20%'
WHERE imd_band = '10-20';

-- 3. Confirm the old value no longer exists
SELECT
    COUNT(*) AS remaining_unstandardised_records
FROM student_enrolment
WHERE imd_band = '10-20';

-- 4. Confirm the corrected value exists
SELECT
    imd_band,
    COUNT(*) AS record_count
FROM student_enrolment
WHERE imd_band = '10-20%'
GROUP BY imd_band;

-- 5. Confirm the staging table still preserves the raw source value
SELECT
    imd_band,
    COUNT(*) AS raw_record_count
FROM stg_student_info
WHERE imd_band = '10-20'
GROUP BY imd_band; --WHERE imd_band IN ('10-20', '10-20%')



-- DQ10: Count missing imd_band values in curated enrolment table
SELECT
    COUNT(*) AS missing_imd_band_records
FROM student_enrolment
WHERE imd_band IS NULL;

-- DQ11: Count missing assessment scores
SELECT
    COUNT(*) AS missing_score_records
FROM assessment_submission
WHERE score IS NULL;


-- DQ12a: Count missing registration dates
SELECT
    COUNT(*) AS missing_date_registration_records
FROM student_enrolment
WHERE date_registration IS NULL;

-- DQ12b: Withdrawn students with missing unregistration dates
SELECT
    COUNT(*) AS withdrawn_missing_unregistration_date
FROM student_enrolment
WHERE final_result = 'Withdrawn'
  AND date_unregistration IS NULL;


  -- DQ12c: Non-withdrawn students with an unregistration date
SELECT
    COUNT(*) AS non_withdrawn_with_unregistration_date
FROM student_enrolment
WHERE final_result <> 'Withdrawn'
  AND date_unregistration IS NOT NULL;


  -- DQ13: Scores outside valid range
SELECT
    COUNT(*) AS invalid_score_records
FROM assessment_submission
WHERE score IS NOT NULL
  AND (score < 0 OR score > 100);


  -- DQ14: Assessment weights outside valid range
SELECT
    COUNT(*) AS invalid_weight_records
FROM assessment
WHERE weight < 0 OR weight > 100;


-- DQ15: Invalid final_result categories
SELECT
    final_result,
    COUNT(*) AS record_count
FROM student_enrolment
WHERE final_result NOT IN ('Pass', 'Fail', 'Withdrawn', 'Distinction')
   OR final_result IS NULL
GROUP BY final_result;


-- DQ16: Invalid gender categories
SELECT
    gender,
    COUNT(*) AS record_count
FROM student_enrolment
WHERE gender NOT IN ('M', 'F')
   OR gender IS NULL
GROUP BY gender;

-- DQ17: Invalid disability categories
SELECT
    disability,
    COUNT(*) AS record_count
FROM student_enrolment
WHERE disability NOT IN ('Y', 'N')
   OR disability IS NULL
GROUP BY disability;

-- DQ18: Invalid VLE week ranges
SELECT
    COUNT(*) AS invalid_week_range_records
FROM vle_material
WHERE week_from IS NOT NULL
  AND week_to IS NOT NULL
  AND week_from > week_to;


  -- DQ19: Invalid sum_click values
SELECT
    COUNT(*) AS invalid_sum_click_records
FROM vle_interaction
WHERE sum_click < 0;


-- DQ20: Foreign key validation
PRAGMA foreign_key_check;


-- DQ21: SQLite integrity validation
PRAGMA integrity_check;