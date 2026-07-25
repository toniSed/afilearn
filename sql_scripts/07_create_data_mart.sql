-- Phase 7: Data warehouse / data mart star schema
-- Business process: Student learning outcome per module presentation
-- Grain: one row per student enrolment in a module presentation

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS fact_student_learning_outcome;
DROP TABLE IF EXISTS dim_registration;
DROP TABLE IF EXISTS dim_outcome;
DROP TABLE IF EXISTS dim_module_presentation;
DROP TABLE IF EXISTS dim_student;

CREATE TABLE dim_student (
    student_key INTEGER PRIMARY KEY AUTOINCREMENT,
    id_student INTEGER NOT NULL,
    gender TEXT,
    region TEXT,
    highest_education TEXT,
    imd_band TEXT,
    age_band TEXT,
    disability TEXT,
    UNIQUE (id_student, gender, region, highest_education, imd_band, age_band, disability)
);

CREATE TABLE dim_module_presentation (
    module_presentation_key INTEGER PRIMARY KEY AUTOINCREMENT,
    code_module TEXT NOT NULL,
    code_presentation TEXT NOT NULL,
    module_presentation_length INTEGER,
    presentation_year INTEGER,
    presentation_season TEXT,
    UNIQUE (code_module, code_presentation)
);

CREATE TABLE dim_outcome (
    outcome_key INTEGER PRIMARY KEY AUTOINCREMENT,
    final_result TEXT NOT NULL UNIQUE,
    outcome_group TEXT NOT NULL,
    is_successful_completion INTEGER NOT NULL CHECK (is_successful_completion IN (0, 1))
);

CREATE TABLE dim_registration (
    registration_key INTEGER PRIMARY KEY AUTOINCREMENT,
    date_registration INTEGER,
    date_unregistration INTEGER,
    registration_timing_group TEXT,
    unregistration_timing_group TEXT,
    UNIQUE (
        date_registration,
        date_unregistration,
        registration_timing_group,
        unregistration_timing_group
    )
);

CREATE TABLE fact_student_learning_outcome (
    fact_learning_outcome_id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_key INTEGER NOT NULL,
    module_presentation_key INTEGER NOT NULL,
    outcome_key INTEGER NOT NULL,
    registration_key INTEGER NOT NULL,

    studied_credits INTEGER,
    num_of_prev_attempts INTEGER,
    assessment_submission_count INTEGER,
    average_assessment_score REAL,
    total_vle_clicks INTEGER,
    active_vle_days INTEGER,
    pass_flag INTEGER NOT NULL CHECK (pass_flag IN (0, 1)),
    fail_flag INTEGER NOT NULL CHECK (fail_flag IN (0, 1)),
    withdrawn_flag INTEGER NOT NULL CHECK (withdrawn_flag IN (0, 1)),
    distinction_flag INTEGER NOT NULL CHECK (distinction_flag IN (0, 1)),

    FOREIGN KEY (student_key)
        REFERENCES dim_student (student_key),

    FOREIGN KEY (module_presentation_key)
        REFERENCES dim_module_presentation (module_presentation_key),

    FOREIGN KEY (outcome_key)
        REFERENCES dim_outcome (outcome_key),

    FOREIGN KEY (registration_key)
        REFERENCES dim_registration (registration_key)
);

CREATE INDEX idx_fact_learning_student
ON fact_student_learning_outcome (student_key);

CREATE INDEX idx_fact_learning_module_presentation
ON fact_student_learning_outcome (module_presentation_key);

CREATE INDEX idx_fact_learning_outcome
ON fact_student_learning_outcome (outcome_key);

CREATE INDEX idx_fact_learning_registration
ON fact_student_learning_outcome (registration_key);