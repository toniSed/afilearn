PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS vle_interaction;
DROP TABLE IF EXISTS vle_material;
DROP TABLE IF EXISTS assessment_submission;
DROP TABLE IF EXISTS assessment;
DROP TABLE IF EXISTS student_enrolment;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS module_presentation;
DROP TABLE IF EXISTS module;

CREATE TABLE module (
    code_module TEXT PRIMARY KEY
);

CREATE TABLE module_presentation (
    code_module TEXT NOT NULL,
    code_presentation TEXT NOT NULL,
    module_presentation_length INTEGER NOT NULL CHECK (module_presentation_length > 0),
    PRIMARY KEY (code_module, code_presentation),
    FOREIGN KEY (code_module)
        REFERENCES module (code_module)
);

CREATE TABLE student (
    id_student INTEGER PRIMARY KEY
);

CREATE TABLE student_enrolment (
    code_module TEXT NOT NULL,
    code_presentation TEXT NOT NULL,
    id_student INTEGER NOT NULL,
    gender TEXT NOT NULL CHECK (gender IN ('M', 'F')),
    region TEXT NOT NULL,
    highest_education TEXT NOT NULL,
    imd_band TEXT,
    age_band TEXT NOT NULL CHECK (age_band IN ('0-35', '35-55', '55<=')),
    num_of_prev_attempts INTEGER NOT NULL CHECK (num_of_prev_attempts >= 0),
    studied_credits INTEGER NOT NULL CHECK (studied_credits > 0),
    disability TEXT NOT NULL CHECK (disability IN ('Y', 'N')),
    final_result TEXT NOT NULL CHECK (final_result IN ('Pass', 'Fail', 'Withdrawn', 'Distinction')),
    date_registration INTEGER,
    date_unregistration INTEGER,
    PRIMARY KEY (code_module, code_presentation, id_student),
    FOREIGN KEY (code_module, code_presentation)
        REFERENCES module_presentation (code_module, code_presentation),
    FOREIGN KEY (id_student)
        REFERENCES student (id_student)
);

CREATE TABLE assessment (
    id_assessment INTEGER PRIMARY KEY,
    code_module TEXT NOT NULL,
    code_presentation TEXT NOT NULL,
    assessment_type TEXT NOT NULL CHECK (assessment_type IN ('TMA', 'CMA', 'Exam')),
    assessment_date INTEGER,
    weight REAL NOT NULL CHECK (weight >= 0 AND weight <= 100),
    FOREIGN KEY (code_module, code_presentation)
        REFERENCES module_presentation (code_module, code_presentation)
);

CREATE TABLE assessment_submission (
    id_assessment INTEGER NOT NULL,
    id_student INTEGER NOT NULL,
    date_submitted INTEGER NOT NULL,
    is_banked INTEGER NOT NULL CHECK (is_banked IN (0, 1)),
    score REAL CHECK (score >= 0 AND score <= 100),
    PRIMARY KEY (id_assessment, id_student),
    FOREIGN KEY (id_assessment)
        REFERENCES assessment (id_assessment),
    FOREIGN KEY (id_student)
        REFERENCES student (id_student)
);

CREATE TABLE vle_material (
    id_site INTEGER PRIMARY KEY,
    code_module TEXT NOT NULL,
    code_presentation TEXT NOT NULL,
    activity_type TEXT NOT NULL,
    week_from INTEGER,
    week_to INTEGER,
    CHECK (week_from IS NULL OR week_to IS NULL OR week_from <= week_to),
    FOREIGN KEY (code_module, code_presentation)
        REFERENCES module_presentation (code_module, code_presentation)
);

CREATE TABLE vle_interaction (
    interaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
    code_module TEXT NOT NULL,
    code_presentation TEXT NOT NULL,
    id_student INTEGER NOT NULL,
    id_site INTEGER NOT NULL,
    interaction_date INTEGER NOT NULL,
    sum_click INTEGER NOT NULL CHECK (sum_click >= 0),
    FOREIGN KEY (code_module, code_presentation, id_student)
        REFERENCES student_enrolment (code_module, code_presentation, id_student),
    FOREIGN KEY (id_site)
        REFERENCES vle_material (id_site)
);

CREATE INDEX idx_student_enrolment_result
    ON student_enrolment (final_result);

CREATE INDEX idx_assessment_module_presentation
    ON assessment (code_module, code_presentation);

CREATE INDEX idx_assessment_submission_student
    ON assessment_submission (id_student);

CREATE INDEX idx_vle_interaction_enrolment
    ON vle_interaction (code_module, code_presentation, id_student);

CREATE INDEX idx_vle_interaction_site_date
    ON vle_interaction (id_site, interaction_date);
