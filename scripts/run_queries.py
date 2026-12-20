#!/usr/bin/env python3
"""01 -> 02 -> 03 SQL을 새 DB에서 순서대로 실행하고 results/query_results.md 를 생성한다."""
import re
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SQL = ROOT / "sql"
OUT = ROOT / "results" / "query_results.md"
DB = ROOT / "student_mgmt.db"  # .gitignore 로 제외


def run_script(conn, path):
    conn.executescript(path.read_text(encoding="utf-8"))


def split_statements(sql):
    stmts, buf = [], ""
    for line in sql.splitlines(keepends=True):
        if not buf and (not line.strip() or line.lstrip().startswith("--")):
            continue
        buf += line
        if sqlite3.complete_statement(buf):
            stmts.append(buf.strip())
            buf = ""
    return stmts


def md_table(cols, rows):
    esc = lambda v: "NULL" if v is None else str(v).replace("|", "\\|")
    out = ["| " + " | ".join(cols) + " |", "|" + "|".join(["---"] * len(cols)) + "|"]
    out += ["| " + " | ".join(esc(v) for v in r) + " |" for r in rows]
    return "\n".join(out)


def main():
    if DB.exists():
        DB.unlink()
    conn = sqlite3.connect(DB)
    conn.execute("PRAGMA foreign_keys = ON")
    run_script(conn, SQL / "01_schema.sql")
    run_script(conn, SQL / "02_sample_data.sql")

    text = (SQL / "03_queries.sql").read_text(encoding="utf-8")
    blocks = re.split(r"(?m)^-- \[(Q\d+)\] (.*)$", text)
    # blocks = [preamble, id, title, body, id, title, body, ...]
    md = [
        "# 쿼리 실행 결과",
        "",
        "`scripts/run_all.sh` 로 자동 생성된 문서입니다. (DB: SQLite, 새 DB에서 01 -> 02 -> 03 순서로 실행)",
        "",
    ]
    for i in range(1, len(blocks), 3):
        qid, title, body = blocks[i], blocks[i + 1].strip(), blocks[i + 2]
        sql_lines = [l for l in body.splitlines() if not l.lstrip().startswith("--")]
        # 구분선 주석(-----)과 설명 주석 중 해당 블록 것만 사용
        block_desc = []
        for l in body.splitlines():
            if l.startswith("-- ") and not set(l[2:].strip()) <= {"-"}:
                block_desc.append(l[3:].strip())
            elif l.strip() and not l.startswith("--"):
                break
        sql_text = "\n".join(sql_lines).strip()

        md += [f"## {qid}. {title}", ""]
        for d in block_desc:
            md += [f"> {d}", ""]
        md += ["```sql", sql_text, "```", ""]
        for stmt in split_statements(sql_text):
            cur = conn.execute(stmt)
            if cur.description:
                cols = [d[0] for d in cur.description]
                rows = cur.fetchall()
                md += [md_table(cols, rows), "", f"*({len(rows)}행)*", ""]
            else:
                md += [f"*(실행 완료, 영향 행 수: {cur.rowcount})*" if cur.rowcount >= 0 else "*(실행 완료)*", ""]
        conn.commit()

        image = Path("screenshots") / f"{qid}.png"
        if (OUT.parent / image).is_file():
            md += [f"![{qid} 실제 실행 화면]({image.as_posix()})", ""]

    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text("\n".join(md), encoding="utf-8")
    print(f"완료: {OUT.relative_to(ROOT)} ({(len(blocks) - 1) // 3}개 쿼리)")


if __name__ == "__main__":
    sys.exit(main())
