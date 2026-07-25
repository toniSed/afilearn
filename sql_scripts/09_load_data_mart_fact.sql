-- Phase 7: Load fact table
-- Grain: one row per student enrolment in a module presentation

PRAGMA foreign_keys = ON;

WITH assessment_by_enrolment AS (
    SELECT
        a.code_module,
        a.code_presentation,
        s.id_student,
        COUNT(s.id_assessment) AS assessment_submission_count,
        ROUND(AVG(s.score), 2) AS average_assessment_score
    FROM assessment_submission s
    JOIN assessment a
        ON s.id_assessment = a.id_assessment
    GROUP BY
        a.code_module,
        a.code_presentation,
        s.id_student
),

vle_by_enrolment AS (
    SELECT
        code_module,
        code_presentation,
        id_student,
        SUM(sum_click) AS total_vle_clicks,
        COUNT(DISTINCT interaction_date) AS active_vle_days
    FROM vle_interaction
    GROUP BY
        code_module,
        code_presentation,
        id_student
)

INSERT INTO fact_student_learning_outcome (
    student_key,
    module_presentation_key,
    outcome_key,
    registration_key,
    studied_credits,
    num_of_prev_attempts,
    assessment_submission_count,
    average_assessment_score,
    total_vle_clicks,
    active_vle_days,
    pass_flag,
    fail_flag,
    withdrawn_flag,
    distinction_flag
)
SELECT
    ds.student_key,
    dmp.module_presentation_key,
    do.outcome_key,
    dr.registration_key,

    se.studied_credits,
    se.num_of_prev_attempts,

    COALESCE(ae.assessment_submission_count, 0) AS assessment_submission_count,
    ae.average_assessment_score,

    COALESCE(ve.total_vle_clicks, 0) AS total_vle_clicks,
    COALESCE(ve.active_vle_days, 0) AS active_vle_days,

    CASE WHEN se.final_result = 'Pass' THEN 1 ELSE 0 END AS pass_flag,
    CASE WHEN se.final_result = 'Fail' THEN 1 ELSE 0 END AS fail_flag,
    CASE WHEN se.final_result = 'Withdrawn' THEN 1 ELSE 0 END AS withdrawn_flag,
    CASE WHEN se.final_result = 'Distinction' THEN 1 ELSE 0 END AS distinction_flag

FROM student_enrolment se

JOIN dim_student ds
    ON ds.id_student = se.id_student
   AND ds.gender = se.gender
   AND ds.region = se.region
   AND ds.highest_education = se.highest_education
   AND (
        (ds.imd_band = se.imd_band)
        OR (ds.imd_band IS NULL AND se.imd_band IS NULL)
   )
   AND ds.age_band = se.age_band
   AND ds.disability = se.disability

JOIN dim_module_presentation dmp
    ON dmp.code_module = se.code_module
   AND dmp.code_presentation = se.code_presentation

JOIN dim_outcome do
    ON do.final_result = se.final_result

JOIN dim_registration dr
    ON (
        (dr.date_registration = se.date_registration)
        OR (dr.date_registration IS NULL AND se.date_registration IS NULL)
    )
   AND (
        (dr.date_unregistration = se.date_unregistration)
        OR (dr.date_unregistration IS NULL AND se.date_unregistration IS NULL)
    )

LEFT JOIN assessment_by_enrolment ae
    ON ae.code_module = se.code_module
   AND ae.code_presentation = se.code_presentation
   AND ae.id_student = se.id_student

LEFT JOIN vle_by_enrolment ve
    ON ve.code_module = se.code_module
   AND ve.code_presentation = se.code_presentation
   AND ve.id_student = se.id_student;


   --verify fact table
   SELECT COUNT(*) AS fact_rows
FROM fact_student_learning_outcome;