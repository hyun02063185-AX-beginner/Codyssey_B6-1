#!/bin/bash
# 교육장 Mac에서 기본 SQLite CLI로 새 메모리 DB를 사전 검증한다.
set -eu

fail() { printf '[FAIL] %s\n' "$*" >&2; exit 1; }

ROOT=$(cd "$(dirname "$0")/.." && pwd) || fail '저장소 경로를 확인할 수 없습니다.'
cd "$ROOT" || fail '저장소 루트로 이동할 수 없습니다.'

command -v sqlite3 >/dev/null 2>&1 || fail 'sqlite3를 찾을 수 없습니다. Mac 기본 /usr/bin/sqlite3와 터미널 PATH를 확인하세요.'
sqlite_version=$(sqlite3 -version 2>&1) || fail "SQLite CLI 실행 실패: $sqlite_version"
printf '[ OK ] SQLite CLI: %s\n' "$sqlite_version"

for file in sql/01_schema.sql sql/02_sample_data.sql sql/03_queries.sql; do
  [ -r "$file" ] || fail "SQL 파일을 읽을 수 없습니다: $file. 저장소 복제 상태를 확인하세요."
done

# 원본의 Q01~Q17 표기와 순서를 확인한 뒤 전체 파일을 실행한다.
awk '/^-- \[Q[0-9][0-9]\]/ {
       if (substr($2, 2, 3) != sprintf("Q%02d", ++count)) bad = 1
     }
     END { exit (count != 17 || bad) }' sql/03_queries.sql ||
  fail '원본 쿼리 Q01~Q17 번호 또는 순서가 일치하지 않습니다.'

# 연결 하나에서 스키마, 샘플, 조회부터 수정·삭제까지 순서대로 실행한다.
# -init /dev/null은 사용자 sqlite 초기화 파일을 건너뛰고, -bail은 SQL 오류 시 종료한다.
if ! output=$(sqlite3 -batch -bail -init /dev/null :memory: <<'SQL' 2>&1
.headers off
.mode list
.separator |
.explain off
PRAGMA foreign_keys = ON;
.read sql/01_schema.sql
.read sql/02_sample_data.sql
SELECT 'B61_TABLES', COUNT(*) FROM sqlite_master WHERE type='table';
SELECT 'B61_FKS', COUNT(*)
FROM sqlite_master m, pragma_foreign_key_list(m.name) f WHERE m.type='table';
SELECT 'B61_FK_ON', foreign_keys FROM pragma_foreign_keys;
SELECT 'B61_ROWS', (SELECT COUNT(*) FROM student), (SELECT COUNT(*) FROM teacher),
       (SELECT COUNT(*) FROM subject), (SELECT COUNT(*) FROM course),
       (SELECT COUNT(*) FROM enrollment), (SELECT COUNT(*) FROM score);
SELECT 'B61_INITIAL_FK_ERRORS', COUNT(*) FROM pragma_foreign_key_check;
SELECT 'B61_INITIAL_STATE', (SELECT point FROM score WHERE id=7),
       (SELECT COUNT(*) FROM student WHERE id=15);
.read sql/03_queries.sql
SELECT 'B61_FINAL_STATE', (SELECT point FROM score WHERE id=7),
       (SELECT COUNT(*) FROM student), (SELECT COUNT(*) FROM student WHERE id=15);
SELECT 'B61_FINAL_FK_ON', foreign_keys FROM pragma_foreign_keys;
SELECT 'B61_FINAL_FK_ERRORS', COUNT(*) FROM pragma_foreign_key_check;
SQL
); then
  printf '%s\n' "$output" >&2
  fail 'SQLite CLI 사전 검증 실패. 위 SQL 오류와 SQLite 버전을 확인하세요.'
fi

# Windows 검수 환경의 CRLF와 macOS의 LF를 동일하게 비교한다.
output=$(printf '%s\n' "$output" | tr -d '\r')
require_result() {
  if ! printf '%s\n' "$output" | grep -Fxq -- "$1"; then
    printf '예상: %s\n실제: ' "$1" >&2
    printf '%s\n' "$output" | grep -F -- "${1%%|*}|" >&2 || true
    fail "$2"
  fi
}

require_result 'B61_TABLES|6' '테이블 수 불일치'
require_result 'B61_FKS|5' 'FK 선언 수 불일치'
require_result 'B61_FK_ON|1' '초기 FK 검사 비활성 상태'
require_result 'B61_ROWS|15|10|10|12|26|30' '초기 데이터 행 수 불일치'
require_result 'B61_INITIAL_FK_ERRORS|0' '초기 FK 위반 발견'
require_result 'B61_INITIAL_STATE|58|1' 'Q16·Q17 초기 상태 불일치'
printf '[ OK ] 메모리 DB 스키마 및 샘플 로딩, 테이블 6개, FK 5개/ON/위반 0건\n'
printf '[ OK ] 초기 행 수 student/teacher/subject/course/enrollment/score = 15/10/10/12/26/30\n'
printf '[ OK ] 원본 Q01~Q17 순차 실행 완료\n'
require_result 'B61_FINAL_STATE|62|14|0' 'Q16·Q17 변경 결과 불일치'
require_result 'B61_FINAL_FK_ON|1' '최종 FK 검사 비활성 상태'
require_result 'B61_FINAL_FK_ERRORS|0' '최종 FK 위반 발견'
printf '[ OK ] Q16 점수 62점, Q17 학생 14명, 최종 FK 위반 0건\n'

printf '[DONE] 시연 준비 완료\n'
printf '사전 검증용 메모리 DB는 종료되었습니다. 실제 시연은 새 메모리 연결에서 STEP 0부터 시작합니다.\n'
printf '시연 시작 (저장소 루트에서): sqlite3 -init /dev/null :memory:\n'
