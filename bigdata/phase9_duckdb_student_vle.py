from pathlib import Path
import duckdb
import time

PROJECT_DIR = Path("/Users/anthonysedjoah/Documents/Msc Projects/dbm/afilearn")
DATA_DIR = PROJECT_DIR / "data"
OUTPUT_DIR = PROJECT_DIR / "bigdata_outputs"

OUTPUT_DIR.mkdir(exist_ok=True)

student_vle_csv = DATA_DIR / "studentVle.csv"
student_info_csv = DATA_DIR / "studentInfo.csv"
output_csv = OUTPUT_DIR / "vle_engagement_by_module_result.csv"

query = f"""
COPY (
    WITH vle_by_enrolment AS (
        SELECT
            code_module,
            code_presentation,
            id_student,
            COUNT(*) AS interaction_rows,
            SUM(sum_click) AS total_clicks,
            COUNT(DISTINCT "date") AS active_days
        FROM read_csv_auto('{student_vle_csv}', header = true)
        GROUP BY
            code_module,
            code_presentation,
            id_student
    )

    SELECT
        si.code_module,
        si.code_presentation,
        si.final_result,
        COUNT(*) AS enrolments,
        COUNT(v.id_student) AS enrolments_with_vle_activity,
        SUM(COALESCE(v.interaction_rows, 0)) AS interaction_rows,
        SUM(COALESCE(v.total_clicks, 0)) AS total_clicks,
        ROUND(AVG(COALESCE(v.total_clicks, 0)), 2) AS avg_clicks_per_enrolment,
        ROUND(AVG(COALESCE(v.active_days, 0)), 2) AS avg_active_days_per_enrolment
    FROM read_csv_auto('{student_info_csv}', header = true, nullstr = '?') si
    LEFT JOIN vle_by_enrolment v
        ON si.code_module = v.code_module
       AND si.code_presentation = v.code_presentation
       AND si.id_student = v.id_student
    GROUP BY
        si.code_module,
        si.code_presentation,
        si.final_result
    ORDER BY
        si.code_module,
        si.code_presentation,
        si.final_result
) TO '{output_csv}' (HEADER, DELIMITER ',');
"""

start = time.perf_counter()

con = duckdb.connect()
con.execute(query)
con.close()

elapsed = time.perf_counter() - start

print(f"Created: {output_csv}")
print(f"Processing time: {elapsed:.2f} seconds")