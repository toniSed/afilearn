import json
import sqlite3
from pathlib import Path

PROJECT_DIR = Path("/Users/anthonysedjoah/Documents/Msc Projects/dbm/afilearn")
DB_PATH = PROJECT_DIR / "afilearn.db"
OUTPUT_DIR = PROJECT_DIR / "nosql"

OUTPUT_DIR.mkdir(exist_ok=True)

CODE_MODULE = "FFF"
CODE_PRESENTATION = "2013B"
ID_STUDENT = 517269

query = """
WITH assessment_summary AS (
    SELECT
        a.code_module,
        a.code_presentation,
        s.id_student,
        COUNT(*) AS submission_count,
        ROUND(AVG(s.score), 2) AS average_score,
        SUM(CASE WHEN s.score IS NULL THEN 1 ELSE 0 END) AS missing_score_count
    FROM assessment_submission s
    JOIN assessment a
        ON s.id_assessment = a.id_assessment
    GROUP BY
        a.code_module,
        a.code_presentation,
        s.id_student
),

vle_summary AS (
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
    se.code_module,
    se.code_presentation,
    se.id_student,
    se.gender,
    se.region,
    se.highest_education,
    se.imd_band,
    se.age_band,
    se.disability,
    se.date_registration,
    se.date_unregistration,
    se.final_result,
    mp.module_presentation_length,
    COALESCE(a.submission_count, 0) AS submission_count,
    a.average_score,
    COALESCE(a.missing_score_count, 0) AS missing_score_count,
    COALESCE(v.total_clicks, 0) AS total_clicks,
    COALESCE(v.active_days, 0) AS active_days
FROM student_enrolment se
JOIN module_presentation mp
    ON se.code_module = mp.code_module
   AND se.code_presentation = mp.code_presentation
LEFT JOIN assessment_summary a
    ON se.code_module = a.code_module
   AND se.code_presentation = a.code_presentation
   AND se.id_student = a.id_student
LEFT JOIN vle_summary v
    ON se.code_module = v.code_module
   AND se.code_presentation = v.code_presentation
   AND se.id_student = v.id_student
WHERE se.code_module = ?
  AND se.code_presentation = ?
  AND se.id_student = ?;
"""

conn = sqlite3.connect(DB_PATH)
conn.row_factory = sqlite3.Row

row = conn.execute(query, (CODE_MODULE, CODE_PRESENTATION, ID_STUDENT)).fetchone()
conn.close()

if row is None:
    raise ValueError("No matching student enrolment found.")

profile = {
    "profile_id": f"{row['code_module']}-{row['code_presentation']}-{row['id_student']}",
    "student": {
        "id_student": row["id_student"],
        "gender": row["gender"],
        "region": row["region"],
        "highest_education": row["highest_education"],
        "imd_band": row["imd_band"],
        "age_band": row["age_band"],
        "disability": row["disability"],
    },
    "module_presentation": {
        "code_module": row["code_module"],
        "code_presentation": row["code_presentation"],
        "module_presentation_length": row["module_presentation_length"],
    },
    "registration": {
        "date_registration": row["date_registration"],
        "date_unregistration": row["date_unregistration"],
    },
    "assessment_summary": {
        "submission_count": row["submission_count"],
        "average_score": row["average_score"],
        "missing_score_count": row["missing_score_count"],
    },
    "vle_summary": {
        "total_clicks": row["total_clicks"],
        "active_days": row["active_days"],
    },
    "outcome": {
        "final_result": row["final_result"],
        "success_flag": row["final_result"] in ("Pass", "Distinction"),
        "withdrawn_flag": row["final_result"] == "Withdrawn",
    },
}

output_path = OUTPUT_DIR / f"student_learning_profile_{CODE_MODULE}_{CODE_PRESENTATION}_{ID_STUDENT}.json"

with output_path.open("w", encoding="utf-8") as f:
    json.dump(profile, f, indent=2)

print(f"Created {output_path}")
print(json.dumps(profile, indent=2))