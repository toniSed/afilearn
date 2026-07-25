PRAGMA foreign_keys = ON;

-- 1. Load MODULE from unique module codes
INSERT INTO module (code_module)
SELECT DISTINCT code_module
FROM stg_courses;

-- 2. Load MODULE_PRESENTATION from courses
INSERT INTO module_presentation (
    code_module,
    code_presentation,
    module_presentation_length
)
SELECT
    code_module,
    code_presentation,
    module_presentation_length
FROM stg_courses;

-- 3. Load STUDENT from unique student IDs
INSERT INTO student (id_student)
SELECT DISTINCT id_student
FROM stg_student_info;

-- 4. Load STUDENT_ENROLMENT by combining studentInfo and studentRegistration
INSERT INTO student_enrolment (
    code_module,
    code_presentation,
    id_student,
    gender,
    region,
    highest_education,
    imd_band,
    age_band,
    num_of_prev_attempts,
    studied_credits,
    disability,
    final_result,
    date_registration,
    date_unregistration
)
SELECT
    si.code_module,
    si.code_presentation,
    si.id_student,
    si.gender,
    si.region,
    si.highest_education,
    si.imd_band,
    si.age_band,
    si.num_of_prev_attempts,
    si.studied_credits,
    si.disability,
    si.final_result,
    sr.date_registration,
    sr.date_unregistration
FROM stg_student_info si
JOIN stg_student_registration sr
    ON si.code_module = sr.code_module
   AND si.code_presentation = sr.code_presentation
   AND si.id_student = sr.id_student;

-- 5. Load ASSESSMENT from assessments
INSERT INTO assessment (
    id_assessment,
    code_module,
    code_presentation,
    assessment_type,
    assessment_date,
    weight
)
SELECT
    id_assessment,
    code_module,
    code_presentation,
    assessment_type,
    date AS assessment_date,
    weight
FROM stg_assessments;

-- 6. Load ASSESSMENT_SUBMISSION from studentAssessment
INSERT INTO assessment_submission (
    id_assessment,
    id_student,
    date_submitted,
    is_banked,
    score
)
SELECT
    id_assessment,
    id_student,
    date_submitted,
    is_banked,
    score
FROM stg_student_assessment;

-- 7. Load VLE_MATERIAL from vle
INSERT INTO vle_material (
    id_site,
    code_module,
    code_presentation,
    activity_type,
    week_from,
    week_to
)
SELECT
    id_site,
    code_module,
    code_presentation,
    activity_type,
    week_from,
    week_to
FROM stg_vle;

-- 8. Load VLE_INTERACTION from studentVle
-- interaction_id is not inserted because SQLite generates it automatically.
INSERT INTO vle_interaction (
    code_module,
    code_presentation,
    id_student,
    id_site,
    interaction_date,
    sum_click
)
SELECT
    code_module,
    code_presentation,
    id_student,
    id_site,
    date AS interaction_date,
    sum_click
FROM stg_student_vle;