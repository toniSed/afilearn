import sqlite3
import pandas as pd
from pathlib import Path

PROJECT_DIR = Path("/Users/anthonysedjoah/Documents/Msc Projects/dbm/afilearn")
DATA_DIR = PROJECT_DIR / "data"
DB_PATH = PROJECT_DIR / "afilearn.db"

NA_MARKER = "?"

csv_to_staging = {
    "courses.csv": "stg_courses",
    "assessments.csv": "stg_assessments",
    "vle.csv": "stg_vle",
    "studentInfo.csv": "stg_student_info",
    "studentRegistration.csv": "stg_student_registration",
    "studentAssessment.csv": "stg_student_assessment",
}

conn = sqlite3.connect(DB_PATH)

for csv_file, table_name in csv_to_staging.items():
    csv_path = DATA_DIR / csv_file
    df = pd.read_csv(csv_path, na_values=NA_MARKER)

    df.to_sql(
        table_name,
        conn,
        if_exists="append",
        index=False
    )

    row_count = conn.execute(f"SELECT COUNT(*) FROM {table_name}").fetchone()[0]
    print(f"{table_name}: loaded {row_count:,} rows")

# Load studentVle separately because it is large
student_vle_path = DATA_DIR / "studentVle.csv"

total_loaded = 0
for chunk in pd.read_csv(student_vle_path, na_values=NA_MARKER, chunksize=250_000):
    chunk.to_sql(
        "stg_student_vle",
        conn,
        if_exists="append",
        index=False
    )

    total_loaded += len(chunk)
    print(f"stg_student_vle: loaded {total_loaded:,} rows so far")

conn.commit()
conn.close()

print("Staging load complete.")