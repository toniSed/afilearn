-- Phase 7: Load data mart dimension tables

PRAGMA foreign_keys = ON;

-- 1. Load student dimension
INSERT INTO dim_student (
    id_student,
    gender,
    region,
    highest_education,
    imd_band,
    age_band,
    disability
)
SELECT DISTINCT
    id_student,
    gender,
    region,
    highest_education,
    imd_band,
    age_band,
    disability
FROM student_enrolment;

-- 2. Load module presentation dimension
INSERT INTO dim_module_presentation (
    code_module,
    code_presentation,
    module_presentation_length,
    presentation_year,
    presentation_season
)
SELECT DISTINCT
    code_module,
    code_presentation,
    module_presentation_length,
    CAST(SUBSTR(code_presentation, 1, 4) AS INTEGER) AS presentation_year,
    CASE
        WHEN SUBSTR(code_presentation, 5, 1) = 'B' THEN 'February'
        WHEN SUBSTR(code_presentation, 5, 1) = 'J' THEN 'October'
        ELSE 'Unknown'
    END AS presentation_season
FROM module_presentation;

-- 3. Load outcome dimension
INSERT INTO dim_outcome (
    final_result,
    outcome_group,
    is_successful_completion
)
SELECT 'Pass', 'Successful completion', 1
UNION ALL
SELECT 'Distinction', 'Successful completion', 1
UNION ALL
SELECT 'Fail', 'Unsuccessful completion', 0
UNION ALL
SELECT 'Withdrawn', 'Withdrawal', 0;

-- 4. Load registration dimension
INSERT INTO dim_registration (
    date_registration,
    date_unregistration,
    registration_timing_group,
    unregistration_timing_group
)
SELECT DISTINCT
    date_registration,
    date_unregistration,

    CASE
        WHEN date_registration IS NULL THEN 'Unknown registration date'
        WHEN date_registration < 0 THEN 'Registered before presentation start'
        WHEN date_registration = 0 THEN 'Registered on presentation start'
        WHEN date_registration > 0 THEN 'Registered after presentation start'
        ELSE 'Unknown registration date'
    END AS registration_timing_group,

    CASE
        WHEN date_unregistration IS NULL THEN 'No unregistration date'
        WHEN date_unregistration < 0 THEN 'Unregistered before presentation start'
        WHEN date_unregistration = 0 THEN 'Unregistered on presentation start'
        WHEN date_unregistration > 0 THEN 'Unregistered after presentation start'
        ELSE 'Unknown unregistration date'
    END AS unregistration_timing_group
FROM student_enrolment;