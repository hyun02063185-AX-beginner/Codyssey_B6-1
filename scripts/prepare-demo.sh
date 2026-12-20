#!/bin/bash
# 교육장 Mac에서 새 메모리 DB로 B6-1 시연을 사전 점검한다.
set -eu

fail() { printf '[FAIL] %s\n' "$*" >&2; exit 1; }

ROOT=$(cd "$(dirname "$0")/.." && pwd) || fail '저장소 경로를 확인할 수 없습니다.'
cd "$ROOT" || fail '저장소 루트로 이동할 수 없습니다.'

# Python을 사용할 수 없는 Mac에서도 SQLite CLI로 직접 SQL을 실행할 수 있다.
if command -v sqlite3 >/dev/null 2>&1 && sqlite3 -version >/dev/null 2>&1; then
  printf '[ OK ] SQLite CLI: %s\n' "$(sqlite3 -version)"
else
  printf '[INFO] SQLite CLI 없음. Python 내장 sqlite3가 사용 가능하면 시연할 수 있습니다.\n'
fi

python_help='사용 가능한 python3가 있는 교육장 환경을 확인하세요. SQLite CLI만 있는 경우 docs/peer-review.md의 SQLite CLI 대체 시연을 이용하세요.'
command -v python3 >/dev/null 2>&1 || fail "python3를 찾을 수 없습니다. $python_help"

# 초기화된 macOS의 /usr/bin/python3는 개발자 도구 설치를 요청할 수 있다.
if [ "$(uname -s)" = Darwin ] && [ "$(command -v python3)" = /usr/bin/python3 ]; then
  xcode-select -p >/dev/null 2>&1 || fail "macOS 기본 python3를 사용할 개발자 도구가 준비되지 않았습니다. $python_help"
fi

python_version=$(python3 --version 2>&1) || fail "Python 3 실행 실패: $python_version. $python_help"
case "$python_version" in
  'Python 3.'*) printf '[ OK ] %s\n' "$python_version";;
  *) fail "Python 3가 필요합니다: $python_version. $python_help";;
esac

sqlite_version=$(python3 -B -c 'import sqlite3; print(sqlite3.sqlite_version)' 2>&1) ||
  fail "Python 내장 sqlite3 로딩 실패: $sqlite_version. $python_help"
printf '[ OK ] Python 내장 SQLite: %s\n' "$sqlite_version"

# -B는 가져온 모듈의 __pycache__ 생성을 방지한다. 원본 SQL과 시연 함수를 재사용한다.
if ! PYTHONIOENCODING=utf-8 python3 -B - <<'PY'
import io
import sys
from contextlib import redirect_stdout

sys.path.insert(0, 'scripts')


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


stage = '스키마 및 샘플 데이터 로딩'
try:
    import peer_review as demo

    conn = demo.conn
    print('[ OK ] 메모리 DB에 01_schema.sql → 02_sample_data.sql 로딩')

    stage = '테이블, 초기 데이터 및 FK 검증'
    expected = {'student': 15, 'teacher': 10, 'subject': 10,
                'course': 12, 'enrollment': 26, 'score': 30}
    tables = {row[0] for row in conn.execute("SELECT name FROM sqlite_schema WHERE type='table'")}
    require(tables == set(expected), '테이블 6개 불일치: {}'.format(sorted(tables)))
    for table, count in expected.items():
        actual = conn.execute('SELECT COUNT(*) FROM ' + table).fetchone()[0]
        require(actual == count, '{} 행 수: 예상 {}, 실제 {}'.format(table, count, actual))
    require(conn.execute('PRAGMA foreign_keys').fetchone() == (1,), 'FK 검사 비활성 상태')
    fk_count = sum(len(conn.execute('PRAGMA foreign_key_list(' + table + ')').fetchall())
                   for table in expected)
    require(fk_count == 5, 'FK 선언 수 불일치: {}'.format(fk_count))
    require(not conn.execute('PRAGMA foreign_key_check').fetchall(), '초기 FK 위반 발견')
    print('[ OK ] 테이블 6개, 초기 행 수 15/10/10/12/26/30, FK 5개·ON·위반 0건')

    stage = 'Q01~Q17 및 시연 보조 검증'
    query_ids = ['Q{:02d}'.format(number) for number in range(1, 18)]
    require(list(demo.queries) == query_ids, '원본 쿼리 번호 또는 실행 순서 불일치')
    executed = []
    for name, action in demo.pages():
        stage = name
        with redirect_stdout(io.StringIO()):
            action()
        if name in query_ids:
            executed.append(name)
    require(executed == query_ids, 'Q01~Q17 전체 실행 누락 또는 순서 불일치')
    print('[ OK ] Q01~Q17 순차 실행 및 시연 보조 실험 완료')

    stage = '변경 후 무결성 검증'
    require(conn.execute('SELECT point FROM score WHERE id=7').fetchone() == (62,), 'Q16 결과 불일치')
    require(conn.execute('SELECT COUNT(*) FROM student').fetchone() == (14,), 'Q17 학생 수 불일치')
    require(conn.execute('SELECT COUNT(*) FROM student WHERE id=15').fetchone() == (0,), 'Q17 삭제 결과 불일치')
    require(conn.execute('PRAGMA foreign_keys').fetchone() == (1,), '최종 FK 검사 비활성 상태')
    require(not conn.execute('PRAGMA foreign_key_check').fetchall(), '최종 FK 위반 발견')
    print('[ OK ] Q16 점수 62점, Q17 학생 14명, 최종 FK 위반 0건')
    conn.close()
except Exception as error:
    print('[FAIL] {}: {}'.format(stage, error), file=sys.stderr)
    sys.exit(1)
PY
then
  fail '사전 검증에 실패했습니다. 위 오류와 최신 브랜치의 SQL 파일 및 Python/SQLite 환경을 확인하세요.'
fi

printf '[DONE] 시연 준비 완료\n'
printf '시연 시작 (저장소 루트에서): python3 -B -i scripts/peer_review.py\n'
