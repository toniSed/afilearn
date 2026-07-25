-- Query 1: Outcome summary by module presentation
-- Purpose: Compare pass, fail, withdrawal and distinction rates.
SELECT
    code_module,
    code_presentation,
    COUNT(*) AS enrolments,
    SUM(CASE WHEN final_result = 'Pass' THEN 1 ELSE 0 END) AS pass_count,
    SUM(CASE WHEN final_result = 'Fail' THEN 1 ELSE 0 END) AS fail_count,
    SUM(CASE WHEN final_result = 'Withdrawn' THEN 1 ELSE 0 END) AS withdrawn_count,
    SUM(CASE WHEN final_result = 'Distinction' THEN 1 ELSE 0 END) AS distinction_count,
    ROUND(
        100.0 * SUM(CASE WHEN final_result IN ('Pass', 'Distinction') THEN 1 ELSE 0 END) / COUNT(*),
        1
    ) AS success_rate_pct,
    ROUND(
        100.0 * SUM(CASE WHEN final_result = 'Withdrawn' THEN 1 ELSE 0 END) / COUNT(*),
        1
    ) AS withdrawal_rate_pct
FROM student_enrolment
GROUP BY code_module, code_presentation
ORDER BY code_module, code_presentation;

-- Query 2: Withdrawal timing by module presentation
-- Purpose: Identify modules/presentations with high withdrawal counts and average unregistration timing.

SELECT
    code_module,
    code_presentation,
    COUNT(*) AS total_enrolments,
    SUM(CASE WHEN final_result = 'Withdrawn' THEN 1 ELSE 0 END) AS withdrawn_students,
    SUM(
        CASE
            WHEN final_result = 'Withdrawn'
             AND date_unregistration IS NOT NULL
            THEN 1 ELSE 0
        END
    ) AS withdrawn_with_date,
    SUM(
        CASE
            WHEN final_result = 'Withdrawn'
             AND date_unregistration IS NULL
            THEN 1 ELSE 0
        END
    ) AS withdrawn_missing_date,
    ROUND(
        AVG(
            CASE
                WHEN final_result = 'Withdrawn'
                THEN date_unregistration
            END
        ),
        1
    ) AS avg_unregistration_day
FROM student_enrolment
GROUP BY code_module, code_presentation
ORDER BY withdrawn_students DESC;

-- Query 3: Assessment performance by module, presentation and assessment type
-- Purpose: Compare average scores and low-score rates across assessment types.

SELECT
    a.code_module,
    a.code_presentation,
    a.assessment_type,
    COUNT(s.id_student) AS submissions,
    SUM(CASE WHEN s.score IS NULL THEN 1 ELSE 0 END) AS missing_scores,
    ROUND(AVG(s.score), 1) AS avg_score,
    ROUND(
        100.0 * SUM(CASE WHEN s.score < 40 THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN s.score IS NOT NULL THEN 1 ELSE 0 END), 0),
        1
    ) AS fail_score_rate_pct
FROM assessment a
LEFT JOIN assessment_submission s
    ON s.id_assessment = a.id_assessment
GROUP BY
    a.code_module,
    a.code_presentation,
    a.assessment_type
ORDER BY
    a.code_module,
    a.code_presentation,
    a.assessment_type;

    -- Query 4: Lowest average assessments
-- Purpose: Identify individual assessments with the lowest average scores.

SELECT
    a.code_module,
    a.code_presentation,
    a.id_assessment,
    a.assessment_type,
    a.assessment_date,
    a.weight,
    COUNT(s.id_student) AS submissions,
    ROUND(AVG(s.score), 1) AS avg_score
FROM assessment a
JOIN assessment_submission s
    ON s.id_assessment = a.id_assessment
WHERE s.score IS NOT NULL
GROUP BY
    a.code_module,
    a.code_presentation,
    a.id_assessment,
    a.assessment_type,
    a.assessment_date,
    a.weight
HAVING COUNT(s.id_student) >= 30
ORDER BY avg_score ASC, submissions DESC
LIMIT 15;

-- Query 5: VLE engagement by final result
-- Purpose: Compare VLE engagement patterns across Pass, Fail, Withdrawn and Distinction outcomes.

WITH vle_by_enrolment AS (
    SELECT
        code_module,
        code_presentation,
        id_student,
        SUM(sum_click) AS total_clicks,
        COUNT(DISTINCT interaction_date) AS active_days
    FROM vle_interaction
    GROUP BY
        code_module,
        code_presentation,
        id_student
)
SELECT
    e.final_result,
    COUNT(*) AS enrolments,
    ROUND(AVG(COALESCE(v.total_clicks, 0)), 1) AS avg_total_clicks,
    ROUND(AVG(COALESCE(v.active_days, 0)), 1) AS avg_active_days
FROM student_enrolment e
LEFT JOIN vle_by_enrolment v
    ON e.code_module = v.code_module
   AND e.code_presentation = v.code_presentation
   AND e.id_student = v.id_student
GROUP BY e.final_result
ORDER BY avg_total_clicks DESC;