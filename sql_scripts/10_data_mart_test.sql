SELECT
    dmp.code_module,
    dmp.code_presentation,
    COUNT(*) AS enrolments,
    ROUND(AVG(f.total_vle_clicks), 1) AS avg_vle_clicks,
    ROUND(AVG(f.active_vle_days), 1) AS avg_active_days,
    ROUND(AVG(f.average_assessment_score), 1) AS avg_assessment_score,
    ROUND(100.0 * SUM(f.pass_flag + f.distinction_flag) / COUNT(*), 1) AS success_rate_pct,
    ROUND(100.0 * SUM(f.withdrawn_flag) / COUNT(*), 1) AS withdrawal_rate_pct
FROM fact_student_learning_outcome f
JOIN dim_module_presentation dmp
    ON f.module_presentation_key = dmp.module_presentation_key
GROUP BY
    dmp.code_module,
    dmp.code_presentation
ORDER BY
    dmp.code_module,
    dmp.code_presentation;