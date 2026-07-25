-- Phase 4 verification queries
-- Purpose: confirm that staging and final table loads completed correctly.

PRAGMA foreign_keys = ON;

-- 1. Staging table row counts
SELECT 'stg_courses' AS table_name, COUNT(*) AS row_count FROM stg_courses
UNION ALL
SELECT 'stg_assessments', COUNT(*) FROM stg_assessments
UNION ALL
SELECT 'stg_vle', COUNT(*) FROM stg_vle
UNION ALL
SELECT 'stg_student_info', COUNT(*) FROM stg_student_info
UNION ALL
SELECT 'stg_student_registration', COUNT(*) FROM stg_student_registration
UNION ALL
SELECT 'stg_student_assessment', COUNT(*) FROM stg_student_assessment
UNION ALL
SELECT 'stg_student_vle', COUNT(*) FROM stg_student_vle;

-- 2. Final table row counts
SELECT 'module' AS table_name, COUNT(*) AS row_count FROM module
UNION ALL
SELECT 'module_presentation', COUNT(*) FROM module_presentation
UNION ALL
SELECT 'student', COUNT(*) FROM student
UNION ALL
SELECT 'student_enrolment', COUNT(*) FROM student_enrolment
UNION ALL
SELECT 'assessment', COUNT(*) FROM assessment
UNION ALL
SELECT 'assessment_submission', COUNT(*) FROM assessment_submission
UNION ALL
SELECT 'vle_material', COUNT(*) FROM vle_material
UNION ALL
SELECT 'vle_interaction', COUNT(*) FROM vle_interaction;

-- 3. Foreign key validation
PRAGMA foreign_key_check;

-- 4. SQLite database integrity check
PRAGMA integrity_check;

-- 5. Surrogate key check for VLE_INTERACTION
SELECT
    MIN(interaction_id) AS first_id,
    MAX(interaction_id) AS last_id,
    COUNT(*) AS total_rows
FROM vle_interaction;