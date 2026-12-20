# B6-1 동료평가 시연 안내서

학생 · 수업 · 수강 · 성적을 나누어 저장하고, 키로 연결해 필요한 답을 찾는 과정이다. [B4-1 시연 안내서][b4]처럼 환경 준비 → 직접 명령 실행 → 결과 확인 → 미션 스토리 연결 순서로 진행한다.

**14분 시연** · STEP 0~2 (3분), STEP 3~5 (4분), STEP 6~7 (5분), STEP 8 (2분). 대표 쿼리를 직접 실행하며 나머지는 [전체 17개 실행 증빙](../results/evidence.md)에서 확인한다. [README Quick Start](../README.md#0-quick-start--환경-준비-및-시연-시작)의 `bash scripts/prepare-demo.sh`를 먼저 실행해 `[DONE] 시연 준비 완료`를 확인한다. 준비용 메모리 DB는 이미 종료됐으므로 실제 시연은 STEP 0에서 새 연결을 열고 STEP 8까지 유지한다.

명령은 입력하는 위치에 따라 구분한다.

- **Mac 터미널** · `bash`, `sqlite3`처럼 프로그램을 실행하는 명령.
- **SQLite CLI 전용 명령** · `sqlite>`에서 실행하는 `.headers`, `.mode`, `.read`, `.schema`, `.bail`, `.quit` 등. 점(`.`)으로 시작하며 세미콜론을 붙이지 않는다.
- **SQL문** · `sqlite>`에서 실행하는 `SELECT`, `CREATE INDEX`, `UPDATE`, `DELETE`, `PRAGMA` 등. 문장 끝에 세미콜론(`;`)을 붙인다.

각 코드 블록은 지정된 위치에 그대로 복사하여 실행한다. STEP별 학습 자료는 배포된 스토리 화면과 가이드의 해당 장으로 연결된다. [원고 및 그림 참고 자료](#원고-및-그림-참고-자료)도 함께 확인할 수 있다.

## STEP 0. SQLite 환경 및 DB 준비 (1분)

**확인할 내용** · SQLite CLI 버전, 메모리 DB 접속 및 연결별 FK 검사 활성화.

**실행 · Mac 터미널** · 저장소 루트에서 실행한다.

```bash
sqlite3 -version
sqlite3 -init /dev/null :memory:
```

**실행 · SQLite CLI** · `sqlite>` 프롬프트에서 입력한다.

```sql
.bail on
.headers on
.mode column
.nullvalue NULL
.explain off
PRAGMA foreign_keys = ON;
PRAGMA foreign_keys;
```

**예상 결과** · SQLite 버전이 표시되고 `sqlite>` 프롬프트가 열린다. `foreign_keys` 값은 1이다. 준비 스크립트가 사용한 DB와는 별개의 빈 메모리 DB다.

**설명** · `sqlite3`는 SQL을 실행하는 프로그램이며 `:memory:`는 파일을 만들지 않는 연결이다. `-init /dev/null`은 사용자 SQLite 초기화 파일을 건너뛴다. `.headers on`, `.mode column`은 표 형태의 결과 출력을 설정하고 `.nullvalue NULL`은 NULL을 보이게 한다. FK 검사는 연결마다 명시적으로 켠다. `.bail on`은 예상치 못한 SQL 오류가 있을 때 실행을 중단하도록 설정한다.

**학습 자료** · [미션 스토리 S04-1 · SQL과 DBMS][s04-1] · [가이드 1장 DB 기초][g1] · [학습 노트 6장](mission_study.md#6장-내-pc-에-sqlite-가-기본으로-있는-이유) · [DBMS/SQLite 그림][v1]

## STEP 1. 테이블 설계 및 ERD (1분)

**확인할 내용** · ERD의 6개 테이블과 1:N 관계 5개가 실제 스키마와 맞는지 확인한다.

![기존 B6-1 ERD](images/erd.png)

**실행 · SQLite CLI** · [01_schema.sql](../sql/01_schema.sql)을 새 메모리 연결에서 실행하고 CREATE TABLE 구조를 확인한다.

```sql
.read sql/01_schema.sql
.tables
.schema student
.schema enrollment
SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name;
SELECT m.name AS child, f.[from] AS fk, f.[table] AS parent, f.[to] AS pk
FROM sqlite_master m, pragma_foreign_key_list(m.name) f
WHERE m.type = 'table' ORDER BY m.name, f.id;
```

**예상 결과** · `student`, `teacher`, `subject`, `course`, `enrollment`, `score` 6개. FK는 course → subject/teacher, enrollment → student/course, score → enrollment 총 5개가 표시된다. `.schema` 출력에서 PK, FK, NOT NULL, UNIQUE, CHECK와 선언 타입을 확인한다. [초기 구조 실행 화면](../results/screenshots/00-setup.png)

**설명** · `CREATE TABLE`은 표 구조를 정의한다. PK는 행의 식별자이며 FK는 다른 테이블의 PK를 가리킨다. 학생·수업의 N:M 관계는 `enrollment`를 사이에 놓아 1:N 두 개로 표현한다. ID, 학년, 점수는 INTEGER, 이름·전화번호·요일 등은 TEXT, 날짜는 DATE로 선언한다. SQLite는 별도 DATE 저장 클래스가 없으며 샘플의 YYYY-MM-DD 값은 TEXT로 저장된다. `UNIQUE`는 중복, `NOT NULL`은 누락, `CHECK`는 허용 범위를 검사한다. [전체 25개 컬럼 타입 선택 이유](mission_study.md#8장-데이터-타입-선택-이유)

**학습 자료** · [미션 스토리 S01-1 · ERD 설계도][s01-1] · [S02-3 · 키와 관계][s02-3] · [가이드 2장 모델링][g2] · [가이드 3장 키와 관계][g3] · [6개 테이블 ERD 그림][v2] · [N:M 연결 테이블 그림][v3]

## STEP 2. 샘플 데이터 입력 및 행 수 확인 (1분)

**확인할 내용** · 부모·자식 테이블 입력 순서와 테이블별 초기 행 수.

**실행 · SQLite CLI** · `.echo on`으로 [샘플 SQL](../sql/02_sample_data.sql)의 실제 INSERT 문이 보이도록 로딩한다. 이어서 COUNT 쿼리를 직접 실행한다.

```sql
.echo on
.read sql/02_sample_data.sql
.echo off
SELECT 'student' AS table_name, COUNT(*) AS row_count FROM student
UNION ALL SELECT 'teacher', COUNT(*) FROM teacher
UNION ALL SELECT 'subject', COUNT(*) FROM subject
UNION ALL SELECT 'course', COUNT(*) FROM course
UNION ALL SELECT 'enrollment', COUNT(*) FROM enrollment
UNION ALL SELECT 'score', COUNT(*) FROM score;
PRAGMA foreign_key_check;
```

**예상 결과** · 학생 15, 강사 10, 과목 10, 수업 12, 수강 26, 점수 30행. FK 위반 0행. [초기 행 수 화면](../results/screenshots/00-setup.png)

**설명** · `INSERT INTO ... VALUES (...)`는 표에 행을 추가한다. 부모인 학생·강사·과목을 먼저 넣고 수업 → 수강 → 점수 순서로 넣어야 각 FK가 유효하다. `COUNT(*)`는 테이블 행 수, `UNION ALL`은 각각 센 결과들을 한 표로 합친다. 문태양(id=15)은 수강 신청이 없고 영어 회화(id=12)는 수강생이 없는 가상 데이터다.

**학습 자료** · [미션 스토리 S02-2 · 주제별 표로 나누기][s02-2] · [가이드 3장 키와 관계][g3] · [가이드 4장 무결성][g4] · [샘플 SQL](../sql/02_sample_data.sql)

## STEP 3. PK/FK 및 제약조건 검증 (1.5분)

**확인할 내용** · 없는 부모를 참조하는 수강 입력과 참조 중인 학생 삭제가 차단되고, 실험을 안전하게 되돌릴 수 있는지 확인한다.

**실행 · SQLite CLI** · 아래 두 SQL은 의도적으로 제약조건 오류를 발생시킨다. `.bail off`를 설정하고 오류가 발생해도 `ROLLBACK TO`와 `RELEASE`까지 실행해 SAVEPOINT를 끝낸다.

```sql
PRAGMA foreign_keys;
.bail off
SAVEPOINT integrity_test;
INSERT INTO enrollment(student_id, course_id, enrolled_at)
VALUES (999, 1, '2026-10-01');
DELETE FROM student WHERE id = 1;
ROLLBACK TO integrity_test;
RELEASE integrity_test;
SELECT COUNT(*) AS student_count FROM student;
SELECT COUNT(*) AS enrollment_count FROM enrollment;
PRAGMA foreign_key_check;
```

**예상 결과** · FK 값 1, INSERT와 DELETE 각각 `FOREIGN KEY constraint failed` 오류. 롤백 후 학생 15명·수강 26건, FK 위반 0행. 오류의 접두어는 SQLite 버전에 따라 다를 수 있다. [제약조건 실험 화면](../results/screenshots/01-integrity.png)

**설명** · student_id=999인 학생은 없고 id=1인 학생은 수강 테이블에서 참조 중이다. FK 검사는 이러한 입력과 삭제를 막는다. SAVEPOINT로 실험의 경계를 만들고 `ROLLBACK TO`로 되돌린 뒤 `RELEASE`로 실험을 종료한다. 예상 오류 때문에 이후 시연이 중단되지 않도록 연결 종료까지 `.bail off`를 유지한다. 이후 예상하지 못한 오류가 나오면 다음 STEP으로 넘어가기 전에 원인을 확인한다. 기존 증빙에는 중복 PK, NULL, UNIQUE와 CHECK 위반 및 FK의 연결별 설정 실험도 있다. [FK 연결별 증빙](../results/screenshots/02-fk-connection.png)

**학습 자료** · [미션 스토리 S02-3 · PK와 FK][s02-3] · [가이드 4장 무결성][g4] · [FK 검사 스위치 그림][v4] · [학습 노트 5장](mission_study.md#5장-pk--fk-와-무결성-엑셀과-db-의-차이)

## STEP 4. 기본 조회 (1분)

**확인할 내용** · 조건에 맞는 데이터를 선택하고 정렬·개수 제한을 적용하는 방법.

**실행 · SQLite CLI** · 원본 Q01, Q02의 SELECT 문을 직접 실행한다.

```sql
SELECT id, name, school, school_level, grade
FROM student
WHERE school_level = '중등' AND grade = 2
ORDER BY name;

SELECT id, enrollment_id, exam_date, point
FROM score
ORDER BY point DESC
LIMIT 5;
```

**예상 결과** · Q01은 배현우·이서연·최유나 3명, Q02는 98·97·95·94·93점 5건. [Q01](../results/screenshots/Q01.png) · [Q02](../results/screenshots/Q02.png)

**설명** · `SELECT`는 출력할 열을 고르고 `FROM`은 대상 표를 정한다. `WHERE`는 조건, `AND`는 두 조건 모두 충족, `ORDER BY`는 정렬, `DESC`는 내림차순, `LIMIT`은 최대 행 수를 지정한다.

**학습 자료** · [미션 스토리 S03-1 · SQL로 조회하기][s03-1] · [가이드 5장 SQL][g5]

## STEP 5. JOIN (1.5분)

**확인할 내용** · PK·FK로 여러 표를 연결하고 같은 학생·수강 데이터를 기준으로 INNER JOIN과 LEFT JOIN 결과 차이를 확인한다.

**실행 · SQLite CLI** · 원본 Q05로 학생별 수강 수업 목록을 확인한다.

```sql
SELECT s.name AS student_name, c.course_name, c.weekday
FROM student s
INNER JOIN enrollment e ON e.student_id = s.id
INNER JOIN course c     ON c.id = e.course_id
ORDER BY s.id, c.id;
```

같은 student/enrollment 관계에서 INNER JOIN과 LEFT JOIN의 행 수와 학생 수를 비교하고, 원본 Q08로 짝이 없는 학생을 찾는다.

```sql
SELECT COUNT(*) AS rows, COUNT(DISTINCT s.id) AS students
FROM student s INNER JOIN enrollment e ON e.student_id = s.id;
SELECT COUNT(*) AS rows, COUNT(DISTINCT s.id) AS students
FROM student s LEFT JOIN enrollment e ON e.student_id = s.id;
SELECT s.id, s.name, e.id AS enrollment_id
FROM student s LEFT JOIN enrollment e ON e.student_id = s.id
WHERE s.id = 15;

SELECT s.id, s.name, s.school
FROM student s
LEFT JOIN enrollment e ON e.student_id = s.id
WHERE e.id IS NULL;
```

**예상 결과** · Q05 수강 목록 26행. INNER JOIN 26행/학생 14명, LEFT JOIN 27행/학생 15명. 문태양(id=15)의 enrollment_id는 NULL이고 Q08은 문태양 1행을 반환한다. [Q05](../results/screenshots/Q05.png) · [JOIN 비교](../results/screenshots/03-join-comparison.png) · [Q08](../results/screenshots/Q08.png)

**설명** · `ON`은 일치할 키 값을 지정한다. enrollment의 `student_id`, `course_id`가 학생·수업의 `id`와 연결된다. INNER JOIN은 짝이 있는 행만 반환한다. LEFT JOIN은 왼쪽인 학생의 행을 유지하고 수강 기록이 없으면 오른쪽 열에 NULL을 반환한다. `WHERE e.id IS NULL`은 이 짝 없는 학생을 찾는다.

**학습 자료** · [미션 스토리 S03-2 · JOIN][s03-2] · [S03-3 · INNER와 LEFT][s03-3] · [가이드 6장 JOIN][g6] · [JOIN 비교 그림][v6]

## STEP 6. 집계 및 서브쿼리 (3.5분)

**확인할 내용** · 학생별 집계 Q11의 단계와 전체 평균을 기준으로 비교하는 Q14의 중간값 및 상위 결과.

**실행 · SQLite CLI** · 먼저 Q11에서 연결되는 시험 기록과 학생 수를 확인하고 HAVING 적용 전 그룹별 건수·총점·평균을 계산한다.

```sql
SELECT COUNT(sc.id) AS joined_exams, COUNT(DISTINCT s.id) AS students_with_scores
FROM student s JOIN enrollment e ON e.student_id = s.id
JOIN score sc ON sc.enrollment_id = e.id;

SELECT s.name, COUNT(sc.id) AS exam_count, SUM(sc.point) AS total,
       AVG(sc.point) AS avg_point
FROM student s JOIN enrollment e ON e.student_id = s.id
JOIN score sc ON sc.enrollment_id = e.id
GROUP BY s.id, s.name
ORDER BY avg_point DESC;
```

원본 Q11을 실행해 평균 80점 이상을 선택한다.

```sql
SELECT s.name AS student_name,
       COUNT(sc.id)          AS exam_count,
       ROUND(AVG(sc.point), 1) AS avg_point
FROM student s
INNER JOIN enrollment e ON e.student_id = s.id
INNER JOIN score sc     ON sc.enrollment_id = e.id
GROUP BY s.id, s.name
HAVING AVG(sc.point) >= 80
ORDER BY avg_point DESC;
```

Q14의 전체 평균과 평균 초과 기록을 먼저 센다. 그 뒤 원본 Q14에서 학생·수업을 연결하고 정렬·개수 제한을 적용한다.

```sql
SELECT COUNT(*) AS exams, SUM(point) AS total, AVG(point) AS average FROM score;
SELECT COUNT(*) AS above_average FROM score
WHERE point > (SELECT AVG(point) FROM score);
SELECT COUNT(*) AS joined_rows
FROM score sc JOIN enrollment e ON e.id = sc.enrollment_id
JOIN student s ON s.id = e.student_id JOIN course c ON c.id = e.course_id
WHERE sc.point > (SELECT AVG(point) FROM score);

SELECT s.name AS student_name, c.course_name, sc.point
FROM score sc
INNER JOIN enrollment e ON e.id = sc.enrollment_id
INNER JOIN student s    ON s.id = e.student_id
INNER JOIN course c     ON c.id = e.course_id
WHERE sc.point > (SELECT AVG(point) FROM score)
ORDER BY sc.point DESC
LIMIT 10;
```

**예상 결과** · Q11은 시험 기록 30건/학생 14명, HAVING 전 14그룹, 적용 후 6명(이서연 91.3, 오서현 90.3, 홍지민 89.0, 장예린 88.5, 김민준 83.7, 정도윤 80.3). Q14는 30건·총점 2,400점·평균 80점, 평균 초과 16건, JOIN 후에도 16건, 최종 10건(98~88점). [Q11 중간 집계](../results/screenshots/Q11-steps.png) · [Q11](../results/screenshots/Q11.png) · [Q14 중간 검증](../results/screenshots/Q14-steps.png) · [Q14](../results/screenshots/Q14.png)

**설명** · 시험 기록을 학생 ID별로 GROUP BY한 후 COUNT·SUM·AVG를 계산한다. 이서연은 274/3점이고 임건우는 159/2=79.5점이라 HAVING 조건을 통과하지 못한다. HAVING은 그룹의 실제 평균에 적용하며 ROUND는 표시값을 계산한다. Q14 서브쿼리는 전체 시험 기록의 AVG 80을 구하고 바깥 WHERE에서 각 점수와 비교한다. `>`는 80점 자체를 제외하고 `ORDER BY ... DESC`, `LIMIT 10`으로 상위 10건을 구한다. 위 계산은 논리적 풀이 순서이며 엔진의 물리적 실행 계획은 STEP 7에서 확인한다. [Q11·Q14 단계별 해설](mission_study.md#9장-복잡한-쿼리-단계별-해설)

**학습 자료** · [미션 스토리 S04-1 · SQL의 집계·조회 역할][s04-1] · [가이드 7장 집계][g7] · [가이드 8장 서브쿼리·인덱스][g8] · [그룹 집계 그림][v7] · [서브쿼리 그림][v8s]

## STEP 7. 인덱스 및 실행 계획 (1.5분)

**확인할 내용** · Q15 인덱스 생성 전후 실행 계획과 기존 UNIQUE 자동 인덱스의 관계.

**실행 · SQLite CLI** · 명시적 인덱스를 만들기 전에 현재 인덱스와 계획을 확인한다.

```sql
PRAGMA index_list('enrollment');
PRAGMA index_info('sqlite_autoindex_enrollment_1');
EXPLAIN QUERY PLAN SELECT * FROM enrollment WHERE student_id = 5;
```

원본 Q15와 생성 후 조회를 실행한다.

```sql
CREATE INDEX IF NOT EXISTS idx_enrollment_student_id ON enrollment (student_id);
EXPLAIN QUERY PLAN
SELECT * FROM enrollment WHERE student_id = 5;
PRAGMA index_list('enrollment');
SELECT * FROM enrollment WHERE student_id = 5;
```

**예상 결과** · 생성 전 `SEARCH ... USING INDEX sqlite_autoindex_enrollment_1 (student_id=?)`, 생성 후 검증 환경에서는 `SEARCH ... USING INDEX idx_enrollment_student_id (student_id=?)`. 두 인덱스가 목록에 표시되며 학생 5번 수강은 2건(id 9, 10)이다. SQLite 버전·옵티마이저에 따라 선택하는 계획과 부가 열 값은 달라질 수 있으므로 실제 detail을 확인한다. [생성 전](../results/screenshots/Q15-before.png) · [생성 후](../results/screenshots/Q15.png) · [인덱스 목록](../results/screenshots/Q15-after.png)

**설명** · `EXPLAIN QUERY PLAN`은 쿼리의 검색 방식을 보여 준다. `UNIQUE(student_id, course_id)`를 선언하면 자동 복합 인덱스가 이미 만들어져 첫 열 student_id로 탐색할 수 있다. 명시적 인덱스와 목적이 겹칠 가능성이 있다. 인덱스는 탐색에 유리하지만 저장 공간과 갱신 비용이 생긴다. 실행 계획만 확인했으며 속도 향상 수치는 측정하지 않았다.

**학습 자료** · [미션 스토리 S04-2 · 구조를 이해하고 결과 검증하기][s04-2] · [가이드 8장 서브쿼리·인덱스][g8] · [인덱스 그림][v8i]

## STEP 8. UPDATE 및 DELETE (2분)

**확인할 내용** · 조회와 집계를 끝낸 뒤 Q16·Q17의 변경 전후 값, 영향 행 수와 최종 FK 무결성을 확인한다.

**실행 · SQLite CLI** · Q16 점수 정정과 Q17 수강이 없는 학생 삭제를 한 번씩 실행한다. 각 변경 직후 `changes()`를 조회한다.

```sql
SELECT id, point FROM score WHERE id = 7;
UPDATE score SET point = 62 WHERE id = 7;
SELECT changes() AS updated_rows;
SELECT id, point FROM score WHERE id = 7;

SELECT COUNT(*) AS student_count_before FROM student;
DELETE FROM student
WHERE id = 15
  AND id NOT IN (SELECT student_id FROM enrollment);
SELECT changes() AS deleted_rows;
SELECT COUNT(*) AS student_count_after FROM student;
PRAGMA foreign_keys;
PRAGMA foreign_key_check;
```

**예상 결과** · 점수 58 → 62점, updated_rows=1. 학생 15 → 14명, deleted_rows=1. FK 검사 1, FK 위반 0행. [Q16](../results/screenshots/Q16.png) · [Q17](../results/screenshots/Q17.png) · [최종 FK 및 재실행 검증](../results/screenshots/04-final-state.png)

**설명** · UPDATE와 DELETE는 DB의 상태를 변경하므로 WHERE로 대상을 제한하고 전후 조회와 영향 행 수를 확인한다. Q17은 `student.id = 15`이고 수강 신청이 없는 학생만 삭제한다. FK 위반이 없는지 최종 점검한다. 다시 시연할 때는 현재 SQLite CLI를 다음 명령으로 종료한 뒤 STEP 0의 새 연결부터 스키마와 샘플 데이터를 다시 로딩한다.

```sql
.quit
```

**학습 자료** · [미션 스토리 S04-1 · SQL의 수정 역할][s04-1] · [가이드 9장 수정·삭제][g9] · [수정·삭제 그림][v9] · [학습 및 문제 해결 기록](mission_study.md#10장-학습-및-문제-해결-기록)

## 준비 환경 및 링크 검증 기록

2026-12-20 Windows의 Git Bash 5.3.9 및 공식 휴대용 SQLite CLI 3.55.0으로 검수했다. 검수용 CLI는 공식 배포 파일의 SHA3-256을 확인하여 임시 폴더에서만 사용했다. 교육장 Mac의 시연에는 기본 `sqlite3`를 사용한다.

| 검수 대상 | 실제 확인 결과 |
|---|---|
| 준비 스크립트 | `bash -n` 성공, Python 명령이 없는 PATH에서 2회 연속 `[DONE]` 확인. SQLite CLI 부재 및 원본 SQL 오류를 모의한 실패 경로에서 정상 완료 메시지가 나오지 않음 |
| 데이터 보호 | 사용자 DB가 있는 격리 복사본에서 반복 실행 전후 파일 해시 일치, 준비 스크립트는 새 메모리 DB를 종료 |
| 직접 시연 | STEP 0~8의 모든 SQL·CLI 코드 블록을 한 SQLite 연결에서 순서대로 실행, 결과 비교 완료. 예상 FK 오류 2건 이후에도 STEP 8까지 실행 및 롤백 후 초기 행 수 확인 |
| 조회·집계·인덱스 | JOIN 26/27행, Q11 14그룹 → 6그룹, Q14 30건·2,400점·평균 80점·초과 16건·상위 10건, Q15 자동/명시적 인덱스 SEARCH 관찰 |
| 변경·초기화 | Q16 58 → 62점, Q17 15 → 14명, 각각 변경 1행, 최종 FK 위반 0행. 새 연결은 빈 DB이고 스키마·샘플 재적용 후 58점·15명 확인 |
| 링크·산출물 | 실제 GitHub Pages의 스토리 8개 화면 ID와 가이드 9개 장 제목 확인. 기존 SQL, 실행 결과 텍스트, PNG 27개, 학습 노트, Python 스크립트 보존 |

예상 FK 오류가 있는 SQL 블록을 일괄 입력으로 검수했을 때 CLI 종료 코드는 1이었지만 `.bail off` 상태에서 이후 명령과 `.quit`까지 완료됐다. 이는 예상 오류를 포함한 검수 결과이다. 준비 스크립트의 전체 쿼리 사전 검증은 오류 없이 종료됐다.

실제 교육장 Intel iMac/macOS 및 기본 Bash 3.2에서의 현장 실행은 미검증이다. 사용한 셸 구문은 Bash 3.2에서 지원되는 기능으로 구성했으며, 표기한 14분은 시연 목표 시간이다. [SQLite 공식 CLI 문서](https://sqlite.org/cli.html)

## 원고 및 그림 참고 자료

배포 화면에 사용된 기존 원고 및 시각 자료를 참조할 수 있다.

| 자료 | 원고 및 그림 |
|---|---|
| 미션 스토리 | [Scene 01 원고][story1] · [Scene 02 원고][story2] · [Scene 03 원고][story3] · [Scene 04 원고][story4] |
| 학습 가이드 1~3장 | [1장 원고][g1-source] · [2장 원고][g2-source] · [3장 원고][g3-source] · [DBMS/SQLite 그림][v1] · [ERD 그림][v2] · [N:M 그림][v3] |
| 학습 가이드 4~6장 | [4장 원고][g4-source] · [5장 원고][g5-source] · [6장 원고][g6-source] · [FK 검사 그림][v4] · [JOIN 비교 그림][v6] |
| 학습 가이드 7~9장 | [7장 원고][g7-source] · [8장 원고][g8-source] · [9장 원고][g9-source] · [집계 그림][v7] · [서브쿼리 그림][v8s] · [인덱스 그림][v8i] · [수정·삭제 그림][v9] |

[b4]: https://github.com/hyun02063185-AX-beginner/Codyssey_B4-1/blob/main/docs/peer-review.md
[s01-1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=01&screen=1
[s02-2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=02&screen=2
[s02-3]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=02&screen=3
[s03-1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=03&screen=1
[s03-2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=03&screen=2
[s03-3]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=03&screen=3
[s04-1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=04&screen=1
[s04-2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=04&screen=2
[g1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/01-database-basics
[g2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/02-data-modeling
[g3]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/03-keys-relations
[g4]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/04-data-integrity
[g5]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/05-sql-queries
[g6]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/06-sql-joins
[g7]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/07-group-aggregation
[g8]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/08-subquery-index
[g9]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/09-update-delete
[story1]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-stories/main-m11/storyboard-v0.2.md#scene-01--데이터베이스의-설계도
[story2]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-stories/main-m11/storyboard-v0.2.md#scene-02--왜-나누고-연결할까
[story3]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-stories/main-m11/storyboard-v0.2.md#scene-03--나눈-데이터를-어떻게-사용할까
[story4]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-stories/main-m11/storyboard-v0.2.md#scene-04--그래서-데이터베이스를-배우는-이유
[g1-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/01-database-basics.md
[g2-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/02-data-modeling.md
[g3-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/03-keys-relations.md
[g4-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/04-data-integrity.md
[g5-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/05-sql-queries.md
[g6-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/06-sql-joins.md
[g7-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/07-group-aggregation.md
[g8-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/08-subquery-index.md
[g9-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/09-update-delete.md
[v1]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v01-dbms-sqlite.svg
[v2]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v02-data-modeling.svg
[v3]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v03-nm-junction.svg
[v4]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v04-fk-switch.svg
[v6]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v06-sql-joins.svg
[v7]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v07-group-aggregation.svg
[v8s]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v08-subquery.svg
[v8i]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v08-index.svg
[v9]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v09-update-delete.svg
