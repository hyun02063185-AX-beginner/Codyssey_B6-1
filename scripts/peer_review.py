#!/usr/bin/env python3
"""Run the original B6-1 SQL against a disposable, in-memory database."""

import argparse
import io
import re
import sqlite3
from contextlib import closing, redirect_stdout

from run_queries import ROOT, SQL, split_statements


def new_db():
    connection = sqlite3.connect(":memory:")
    connection.execute("PRAGMA foreign_keys = ON")
    for name in ("01_schema.sql", "02_sample_data.sql"):
        connection.executescript((SQL / name).read_text(encoding="utf-8"))
    return connection


conn = new_db()
blocks = re.split(r"(?m)^-- \[(Q\d+)\] (.*)$", (SQL / "03_queries.sql").read_text(encoding="utf-8"))
queries = {
    blocks[i]: (blocks[i + 1], "\n".join(line for line in blocks[i + 2].splitlines()
                                         if not line.lstrip().startswith("--")).strip())
    for i in range(1, len(blocks), 3)
}


def show(sql, connection=None):
    """Print the actual statement, result rows or affected row count."""
    if connection is None:
        connection = conn
    print(sql)
    cursor = connection.execute(sql)
    if cursor.description:
        rows = cursor.fetchall()
        print(" | ".join(column[0] for column in cursor.description))
        for row in rows:
            print(" | ".join("NULL" if value is None else str(value) for value in row))
        print(f"({len(rows)} rows)\n")
    else:
        print(f"Affected rows: {cursor.rowcount}\n" if cursor.rowcount >= 0 else "OK\n")


def q(qid):
    title, sql = queries[qid]
    print(f"{qid} — {title}\n")
    for statement in split_statements(sql):
        show(statement)
    conn.commit()


def overview():
    print(f"SQLite {sqlite3.sqlite_version} | :memory: | 01_schema.sql -> 02_sample_data.sql\n")
    show("PRAGMA foreign_keys;")
    show("SELECT name FROM sqlite_schema WHERE type='table' ORDER BY name;")
    show("SELECT m.name AS child, f.[from] AS fk, f.[table] AS parent, f.[to] AS pk\n"
         "FROM sqlite_schema m, pragma_foreign_key_list(m.name) f\n"
         "WHERE m.type='table' ORDER BY m.name, f.id;")
    show("\nUNION ALL\n".join(f"SELECT '{table}' AS table_name, COUNT(*) AS row_count FROM {table}"
                              for table in ("student", "teacher", "subject", "course", "enrollment", "score")) + ";")


def rejected(sql):
    print(sql)
    conn.execute("SAVEPOINT integrity_test")
    try:
        conn.execute(sql)
    except sqlite3.IntegrityError as error:
        print(f"{type(error).__name__}: {error}\n")
    else:
        raise AssertionError("Expected an integrity error")
    finally:
        conn.execute("ROLLBACK TO integrity_test")
        conn.execute("RELEASE integrity_test")


def integrity():
    show("PRAGMA foreign_keys;")
    rejected("INSERT INTO enrollment(student_id, course_id, enrolled_at) VALUES (999, 1, '2026-10-01');")
    rejected("DELETE FROM student WHERE id = 1;")
    rejected("INSERT INTO subject(id, name) VALUES (1, 'test');")
    rejected("INSERT INTO subject(name) VALUES (NULL);")
    rejected("INSERT INTO enrollment(student_id, course_id, enrolled_at) VALUES (1, 1, '2026-10-01');")
    rejected("INSERT INTO score(enrollment_id, exam_date, point) VALUES (1, '2026-10-01', 150);")
    show("PRAGMA foreign_key_check;")


def fk_connection():
    print("Separate disposable connection\n")
    with closing(sqlite3.connect(":memory:")) as other:
        show("PRAGMA foreign_keys;", other)
        other.executescript((SQL / "01_schema.sql").read_text(encoding="utf-8"))
        other.executescript((SQL / "02_sample_data.sql").read_text(encoding="utf-8"))
        show("PRAGMA foreign_keys = OFF;", other)
        show("PRAGMA foreign_keys;", other)
        show("INSERT INTO enrollment(student_id, course_id, enrolled_at) VALUES (999, 1, '2026-10-01');", other)
        show("PRAGMA foreign_key_check;", other)
        other.rollback()
        print("ROLLBACK (test insert only)\n")
        show("PRAGMA foreign_keys = ON;", other)
        show("PRAGMA foreign_key_check;", other)
    print("Original demo connection\n")
    show("PRAGMA foreign_keys;")


def join_comparison():
    for join in ("INNER JOIN", "LEFT JOIN"):
        show(f"SELECT COUNT(*) AS rows, COUNT(DISTINCT s.id) AS students\n"
             f"FROM student s {join} enrollment e ON e.student_id = s.id;")
    show("SELECT s.id, s.name, e.id AS enrollment_id\n"
         "FROM student s LEFT JOIN enrollment e ON e.student_id = s.id WHERE s.id = 15;")


def q11_steps():
    show("SELECT s.name, COUNT(sc.id) AS exam_count, SUM(sc.point) AS total, AVG(sc.point) AS avg_point\n"
         "FROM student s JOIN enrollment e ON e.student_id = s.id\n"
         "JOIN score sc ON sc.enrollment_id = e.id GROUP BY s.id, s.name ORDER BY avg_point DESC;")


def q14_steps():
    show("SELECT COUNT(*) AS exams, SUM(point) AS total, AVG(point) AS average FROM score;")
    show("SELECT COUNT(*) AS above_average FROM score WHERE point > (SELECT AVG(point) FROM score);")
    show("SELECT COUNT(*) AS joined_rows FROM score sc JOIN enrollment e ON e.id = sc.enrollment_id\n"
         "JOIN student s ON s.id = e.student_id JOIN course c ON c.id = e.course_id\n"
         "WHERE sc.point > (SELECT AVG(point) FROM score);")


def date_types():
    for table, column in (("student", "joined_at"), ("enrollment", "enrolled_at"), ("score", "exam_date")):
        show(f"SELECT typeof({column}) AS storage_class, COUNT(*) AS rows,\n"
             f"       MIN({column}) AS first_date, MAX({column}) AS last_date\n"
             f"FROM {table} GROUP BY typeof({column});")


def index_before():
    show("PRAGMA index_list('enrollment');")
    show("PRAGMA index_info('sqlite_autoindex_enrollment_1');")
    show("EXPLAIN QUERY PLAN SELECT * FROM enrollment WHERE student_id = 5;")


def index_after():
    show("PRAGMA index_list('enrollment');")
    show("PRAGMA index_info('idx_enrollment_student_id');")
    show("SELECT * FROM enrollment WHERE student_id = 5;")


def pages():
    yield "00-setup", overview
    yield "00-date-types", date_types
    yield "01-integrity", integrity
    yield "02-fk-connection", fk_connection
    yield "03-join-comparison", join_comparison
    for qid in queries:
        if qid == "Q11":
            yield "Q11-steps", q11_steps
        if qid == "Q14":
            yield "Q14-steps", q14_steps
        if qid == "Q15":
            yield "Q15-before", index_before
        yield qid, lambda qid=qid: q(qid)
        if qid == "Q15":
            yield "Q15-after", index_after
    yield "04-final-state", final_state


def final_state():
    print("After Q16 and Q17\n")
    show("PRAGMA foreign_key_check;")
    print("Recreate an independent :memory: DB from 01 and 02\n")
    with closing(new_db()) as fresh:
        show("SELECT id, point FROM score WHERE id = 7;", fresh)
        show("SELECT COUNT(*) AS student_count FROM student;", fresh)


def capture():
    """Display live execution output and capture actual window pixels (Windows)."""
    import ctypes
    import tkinter as tk
    from PIL import ImageGrab

    ctypes.windll.user32.SetProcessDPIAware()
    root = tk.Tk()
    root.title("B6-1 | SQLite live execution evidence")
    width = min(1800, root.winfo_screenwidth() - 80)
    height = min(1250, root.winfo_screenheight() - 140)
    root.geometry(f"{width}x{height}+20+20")
    root.attributes("-topmost", True)
    header = tk.Label(root, font=("Malgun Gothic", 17, "bold"), anchor="w", padx=16, pady=10)
    header.pack(fill="x")
    output = tk.Text(root, font=("Malgun Gothic", -20), padx=18, pady=8, wrap="none")
    output.pack(expand=True, fill="both")
    folder = ROOT / "results" / "screenshots"
    folder.mkdir(parents=True, exist_ok=True)
    try:
        for name, action in pages():
            buffer = io.StringIO()
            with redirect_stdout(buffer):
                action()
            result = buffer.getvalue()
            print(name, "\n", result, flush=True)
            header.config(text=f"{name}  |  SQLite {sqlite3.sqlite_version}  |  :memory:  |  live execution")
            root.geometry(f"{width}x{height}+20+20")
            output.delete("1.0", "end")
            output.insert("1.0", result.rstrip())
            root.update()
            root.lift()
            root.update()
            for size in range(20, 11, -1):
                output.config(font=("Malgun Gothic", -size))
                root.update()
                if output.yview()[1] >= 1 and output.xview()[1] >= 1:
                    break
            else:
                raise RuntimeError(f"Output does not fit the actual window: {name} ({width}x{height})")
            # Size the real window to its visible output before taking the screenshot.
            last_line = int(output.index("end-1c").split(".")[0])
            lines = [output.dlineinfo(f"{line}.0") for line in range(1, last_line + 1)]
            visible = [line for line in lines if line is not None]
            panel_width = max(header.winfo_reqwidth(), max(x + w for x, y, w, h, _ in visible)) + 50
            panel_height = header.winfo_height() + max(y + h for x, y, w, h, _ in visible) + 30
            root.geometry(f"{min(width, panel_width)}x{min(height, panel_height)}+20+20")
            root.update()
            if output.yview()[1] < 1 or output.xview()[1] < 1:
                root.geometry(f"{width}x{height}+20+20")
            root.after(300)
            root.update()
            if output.yview()[1] < 1 or output.xview()[1] < 1:
                raise RuntimeError(f"Output became clipped before capture: {name}")
            x, y = root.winfo_rootx(), root.winfo_rooty()
            ImageGrab.grab(bbox=(x, y, x + root.winfo_width(), y + root.winfo_height())).save(folder / f"{name}.png")
    finally:
        root.destroy()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--all", action="store_true", help="Run all evidence in order")
    parser.add_argument("--capture", action="store_true", help="Display and capture actual Windows window (Pillow required)")
    args = parser.parse_args()
    if args.capture:
        capture()
    elif args.all:
        for name, action in pages():
            print(f"\n=== {name} ===")
            action()
    else:
        print("Fresh in-memory DB ready. Call overview(), integrity(), q('Q01'), etc.")
