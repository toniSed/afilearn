import sqlite3
import time
from pathlib import Path

DB_PATH = Path("/Users/anthonysedjoah/Documents/Msc Projects/dbm/afilearn/afilearn.db")

query = """
SELECT
    SUM(sum_click) AS total_clicks,
    COUNT(DISTINCT interaction_date) AS active_days
FROM vle_interaction
WHERE code_module = 'FFF'
  AND code_presentation = '2013B'
  AND id_student = 517269;
"""

def time_query(conn, label):
    start = time.perf_counter()
    result = conn.execute(query).fetchone()
    elapsed = time.perf_counter() - start
    print(f"{label}")
    print(f"  result: total_clicks={result[0]}, active_days={result[1]}")
    print(f"  time: {elapsed:.4f} seconds")
    print()

conn = sqlite3.connect(DB_PATH)

conn.execute("DROP INDEX IF EXISTS idx_vle_interaction_enrolment;")
conn.commit()
time_query(conn, "Without index")

conn.execute("""
CREATE INDEX idx_vle_interaction_enrolment
ON vle_interaction (code_module, code_presentation, id_student);
""")
conn.commit()
time_query(conn, "With index")

conn.close()