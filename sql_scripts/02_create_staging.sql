PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS stg_courses;
DROP TABLE IF EXISTS stg_assessments;
DROP TABLE IF EXISTS stg_vle;
DROP TABLE IF EXISTS stg_student_info;
DROP TABLE IF EXISTS stg_student_registration;
DROP TABLE IF EXISTS stg_student_assessment;
DROP TABLE IF EXISTS stg_student_vle;

CREATE TABLE stg_courses (
    code_module TEXT,
    code_presentation TEXT,
    module_presentation_length INTEGER
);

CREATE TABLE stg_assessments (
    code_module TEXT,
    code_presentation TEXT,
    id_assessment INTEGER,
    assessment_type TEXT,
    date INTEGER,
    weight REAL
);

CREATE TABLE stg_vle (
    id_site INTEGER,
    code_module TEXT,
    code_presentation TEXT,
    activity_type TEXT,
    week_from INTEGER,
    week_to INTEGER
);

CREATE TABLE stg_student_info (
    code_module TEXT,
    code_presentation TEXT,
    id_student INTEGER,
    gender TEXT,
    region TEXT,
    highest_education TEXT,
    imd_band TEXT,
    age_band TEXT,
    num_of_prev_attempts INTEGER,
    studied_credits INTEGER,
    disability TEXT,
    final_result TEXT
);

CREATE TABLE stg_student_registration (
    code_module TEXT,
    code_presentation TEXT,
    id_student INTEGER,
    date_registration INTEGER,
    date_unregistration INTEGER
);

CREATE TABLE stg_student_assessment (
    id_assessment INTEGER,
    id_student INTEGER,
    date_submitted INTEGER,
    is_banked INTEGER,
    score REAL
);

CREATE TABLE stg_student_vle (
    code_module TEXT,
    code_presentation TEXT,
    id_student INTEGER,
    id_site INTEGER,
    date INTEGER,
    sum_click INTEGER
);