# B6-1 동료평가 시연 안내서

학생 · 수업 · 수강 · 성적을 나누어 저장하고, 키로 연결해 필요한 답을 찾는 과정이다. **그림으로 먼저 설명하고, SQL을 직접 실행해 그 설명이 맞는지 확인한다.**

> **시각화 설명 → 실제 SQL 실행 → 결과 검증** · STEP마다 이 순서를 반복한다. 터미널은 실제 동작을 확인할 때만 연다.

## 발표 준비

1. [README Quick Start](../README.md#0-quick-start--환경-준비-및-시연-시작)의 `bash scripts/prepare-demo.sh`를 실행해 `[DONE] 시연 준비 완료`를 확인한다. 준비용 메모리 DB는 이미 종료됐으므로 시연은 STEP 0에서 새 연결을 열고 마지막까지 유지한다.
2. 브라우저 탭 2개(스토리용, 가이드용)와 저장소 루트의 터미널 1개를 연다. 아래 표의 링크를 순서대로 연다. PC 폭(1024px 이상)의 창을 사용한다.
3. 가이드 링크는 해당 그림 위치로 이동한다. 그림이 세로로 길어 아래쪽은 스크롤하거나 그림 아래의 `그림 원본 확대 보기`로 연다.

### 발표 화면 순서

목표 시간은 **약 15분**이다.

| STEP | 설명 화면 (이동 순서) | 실제 확인 | 목표 시간 |
|---|---|---|---|
| [0](#step-0-데이터베이스와-sqlite) | [가이드 1장 DBMS/SQLite][f1] | 접속, FK 검사 ON | 1분 |
| [1](#step-1-테이블-설계) | [S01-1][s01-1] → [S01-2][s01-2] | 테이블 6개, FK 5개 | 1.5분 |
| [2](#step-2-데이터-분리-및-입력) | [S02-1][s02-1] → [S02-2][s02-2] | 행 수, 수강 기록 3행 | 1.5분 |
| [3](#step-3-pkfk-및-무결성) | [S02-3][s02-3] → [가이드 4장 제약조건][f4] → [FK 스위치][f4s] | 잘못된 입력 거절 | 2분 |
| [4](#step-4-기본-sql-조회) | [S03-1][s03-1] → [가이드 5장 SQL][f5] | Q01 | 1분 |
| [5](#step-5-join) | [S03-2][s03-2] → [S03-3][s03-3] | Q05, INNER/LEFT 비교 | 2분 |
| [6](#step-6-집계와-서브쿼리) | [가이드 7장 집계][f7] → [가이드 8장 서브쿼리][f8] | Q11, Q14 | 2.5분 |
| [7](#step-7-인덱스) | [가이드 8장 인덱스][f8i] | Q15 전후 실행 계획 | 1분 |
| [8](#step-8-update-및-delete) | [가이드 9장 수정·삭제][f9] | Q16, Q17 | 1분 |
| [정리](#마지막-정리) | [S04-2][s04-2] → [S04-3][s04-3] → [가이드 10장 전체 관계도][f10] | 종료 | 1.5분 |

각 STEP의 **선택 시연**은 15분에 포함하지 않는다. 질문이 있거나 시간이 남을 때 펼치며, 실행하지 않은 쿼리는 [전체 17개 실행 증빙](../results/evidence.md)에서 확인한다. 시간이 부족하면 STEP 6의 중간 결과를 증빙 화면으로 대신한다.

### 명령 입력 위치

- **Mac 터미널** · `bash`, `sqlite3`처럼 프로그램을 실행하는 명령.
- **SQLite CLI 전용 명령** · `sqlite>`에서 실행하는 `.headers`, `.mode`, `.read`, `.schema`, `.bail`, `.quit` 등. 점(`.`)으로 시작하며 세미콜론을 붙이지 않는다.
- **SQL문** · `sqlite>`에서 실행하는 `SELECT`, `CREATE INDEX`, `UPDATE`, `DELETE`, `PRAGMA` 등. 문장 끝에 세미콜론(`;`)을 붙인다.

## STEP 0. 데이터베이스와 SQLite

**1) 설명 화면** · [가이드 1장 · DB, DBMS, SQLite는 서로 다릅니다][f1]

**2) 핵심 설명** · 그림의 ① → ② → ③을 위에서 아래로 짚는다.

- **① SQL** · 필요한 일을 요청하는 **언어**.
- **② DBMS** · 요청을 받아 읽기·쓰기·규칙 검사를 하는 **프로그램**. 이 미션에서는 SQLite다.
- **③ DB** · 규칙에 따라 정리된 **데이터**. 그림은 `student_mgmt.db` 파일이지만, 시연은 원본을 건드리지 않도록 파일 대신 메모리(`:memory:`)를 사용한다.
- 아래쪽 비교에서 SQLite는 별도 서버 없이 동작하는 파일형이라는 점만 짚는다.

**3) 실제 시연** · Mac 터미널의 저장소 루트에서 접속한다.

```bash
sqlite3 -init /dev/null :memory:
```

`sqlite>` 프롬프트에서 출력 형식을 정하고 FK 검사를 켠다.

```sql
.bail on
.headers on
.mode column
.nullvalue NULL
.explain off
PRAGMA foreign_keys = ON;
PRAGMA foreign_keys;
```

**4) 확인할 결과** · `foreign_keys` 값 **1**. SQLite에 접속했고 이 연결의 FK 검사가 켜졌다는 뜻이다. 실제로 막는지는 STEP 3에서 확인한다.

**5) 선택 시연**

<details>
<summary>SQLite 버전 및 접속 옵션</summary>

접속하기 전 Mac 터미널에서 실행한다. 준비 스크립트의 출력에서도 버전을 확인할 수 있다.

```bash
sqlite3 -version
```

`-init /dev/null`은 사용자 SQLite 초기화 파일을 건너뛴다. `.headers on`, `.mode column`은 표 형태로 출력하고 `.nullvalue NULL`은 NULL을 보이게 한다. `.bail on`은 예상치 못한 SQL 오류가 있을 때 실행을 중단하도록 설정한다.

[학습 노트 6장](mission_study.md#6장-내-pc-에-sqlite-가-기본으로-있는-이유) · [S04-1 · SQL과 DBMS][s04-1]

</details>

## STEP 1. 테이블 설계

**1) 설명 화면** · [S01-1 · ERD는 데이터베이스의 설계도][s01-1] → [S01-2 · 상자는 테이블, 선은 관계][s01-2]

**2) 핵심 설명**

- **S01-1** · 상자 **6개**와 선 **5개**를 센다. 이 숫자를 SQL로 확인할 것이다.
- **S01-1** · 가운데 `enrollment`를 짚는다. 학생 한 명이 여러 수업을 듣고 수업 하나에 여러 학생이 있으므로(N:M), 수강 테이블을 사이에 두어 1:N 두 개로 나눴다.
- **S01-2** · `student`와 `enrollment` 사이의 선을 짚는다. 막대 두 개는 반드시 하나, 동그라미와 세 갈래는 0개 이상이다. **동그라미(0개 가능)** 는 STEP 5의 문태양에서 다시 나온다.

**3) 실제 시연** · 설계도를 실제 테이블로 만들고 구조를 확인한다.

```sql
.read sql/01_schema.sql
.tables
SELECT m.name AS child, f.[from] AS fk, f.[table] AS parent, f.[to] AS pk
FROM sqlite_master m, pragma_foreign_key_list(m.name) f
WHERE m.type = 'table' ORDER BY m.name, f.id;
```

**4) 확인할 결과** · 테이블 **6개**, FK **5행**. S01-1로 돌아가 결과의 `child → parent`를 선 하나씩과 맞춘다. course → subject/teacher, enrollment → student/course, score → enrollment다.

**5) 선택 시연**

<details>
<summary>CREATE TABLE 구조와 제약조건 선언 보기</summary>

```sql
.schema student
.schema enrollment
SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name;
```

`.schema` 출력에서 PK, FK, NOT NULL, UNIQUE, CHECK와 선언 타입을 확인한다. ID, 학년, 점수는 INTEGER, 이름·전화번호·요일 등은 TEXT, 날짜는 DATE로 선언한다. SQLite는 별도 DATE 저장 클래스가 없으며 샘플의 YYYY-MM-DD 값은 TEXT로 저장된다. [전체 25개 컬럼 타입 선택 이유](mission_study.md#8장-데이터-타입-선택-이유)

[초기 구조 실행 화면](../results/screenshots/00-setup.png) · [컬럼까지 표시한 ERD](images/erd.png) · [01_schema.sql](../sql/01_schema.sql) · [가이드 2장 모델링][g2] · [N:M 연결 테이블 그림][v3]

</details>

## STEP 2. 데이터 분리 및 입력

**1) 설명 화면** · [S02-1 · 한 표에 모두 넣으면][s02-1] → [S02-2 · 주제별 표로 나누기][s02-2]

**2) 핵심 설명**

- **S02-1** · 점선 칸은 같은 값의 반복이다. 강사 박서준의 이름이 바뀌면 2곳을 고쳐야 하고, 하나를 놓치면 데이터가 어긋난다.
- **S02-2** · 학생과 수업 정보는 각 표에 한 번만 적고, 수강 기록에는 **번호만** 남긴다.
- **단순화 구분** · 화면은 3개 표만 보여 주는 교육용 그림이다. 실제 B6-1은 강사·과목·점수도 나눈 **6개 테이블**이며, `course`에는 강사 이름 대신 `teacher_id`가 있다.
- **입력 순서** · 가리킬 대상이 먼저 있어야 한다. 부모인 학생·강사·과목 → 수업 → 수강 → 점수 순서다. S01-1 ERD에서 선의 1쪽이 부모, N쪽이 자식이다.

**3) 실제 시연** · 샘플 데이터를 넣고 행 수와 수강 기록을 확인한다. 샘플 입력은 **한 번만** 실행한다.

```sql
.read sql/02_sample_data.sql
SELECT 'student' AS table_name, COUNT(*) AS row_count FROM student
UNION ALL SELECT 'teacher', COUNT(*) FROM teacher
UNION ALL SELECT 'subject', COUNT(*) FROM subject
UNION ALL SELECT 'course', COUNT(*) FROM course
UNION ALL SELECT 'enrollment', COUNT(*) FROM enrollment
UNION ALL SELECT 'score', COUNT(*) FROM score;
SELECT id, student_id, course_id FROM enrollment ORDER BY id LIMIT 3;
```

**4) 확인할 결과** · 학생 **15**, 강사 **10**, 과목 **10**, 수업 **12**, 수강 **26**, 점수 **30**행. 수강 기록 첫 3행의 번호 `(1, 1)`, `(1, 2)`, `(2, 1)`은 S02-2의 수강 기록 표와 같다.

**5) 선택 시연**

<details>
<summary>INSERT 문을 화면에 보이며 입력하기 / FK 위반 점검</summary>

INSERT 문을 보여 주려면 위의 `.read` 한 줄을 **대신하여** 아래 3줄을 실행한다. 이미 입력했다면 중복 키 오류가 나므로 실행하지 않고 [샘플 SQL](../sql/02_sample_data.sql)을 연다.

```sql
.echo on
.read sql/02_sample_data.sql
.echo off
```

입력된 모든 FK가 유효한지는 언제든 확인할 수 있다. 결과가 0행이면 위반이 없다.

```sql
PRAGMA foreign_key_check;
```

문태양(id=15)은 수강 신청이 없고 영어 회화(id=12)는 수강생이 없는 가상 데이터다. LEFT JOIN과 DELETE 시연을 위해 의도적으로 넣었다. [초기 행 수 화면](../results/screenshots/00-setup.png) · [가이드 3장 키와 관계][g3]

</details>

## STEP 3. PK/FK 및 무결성

**1) 설명 화면** · [S02-3 · PK와 FK][s02-3] → [가이드 4장 · 잘못된 데이터를 막는 검문소][f4] → [가이드 4장 · 연결마다 켜는 스위치][f4s]

**2) 핵심 설명**

- **S02-3** · ①②의 점선을 따라간다. 수강 기록의 `student_id 1`은 학생 표의 `id 1`(김민준)을, `course_id 1`은 수업 표의 `id 1`(중등 수학 기초)을 가리킨다. PK는 행의 고유 번호, FK는 다른 표의 PK를 가리키는 번호다.
- **검문소 그림** · DBMS가 규칙마다 검사한다. 이 중 **없는 학생 999번의 수강 신청**을 직접 실행한다.
- **스위치 그림** · 세 가지를 구분한다. **선언**(스키마의 FOREIGN KEY) → **설정**(이 연결의 `foreign_keys = ON`) → **실제 동작**(잘못된 입력 거절). 선언만 있고 스위치가 꺼진 연결 B는 잘못된 행을 저장한다.

**3) 실제 시연** · INSERT는 **의도적으로 실패**시킨다. 오류가 나와도 끝까지 입력해 실험을 되돌린다.

```sql
PRAGMA foreign_keys;
.bail off
SAVEPOINT fk_demo;
INSERT INTO enrollment(student_id, course_id, enrolled_at)
VALUES (999, 1, '2026-10-01');
ROLLBACK TO fk_demo;
RELEASE fk_demo;
SELECT COUNT(*) AS enrollment_count FROM enrollment;
```

**4) 확인할 결과** · 설정값 **1**, INSERT는 `FOREIGN KEY constraint failed`로 거절, 수강은 그대로 **26건**. 1은 설정이고, 거절이 실제 동작의 증거다. 오류의 접두어는 SQLite 버전에 따라 다를 수 있다.

예상 오류 때문에 시연이 중단되지 않도록 이후 `.bail off`를 유지한다. 이후 예상하지 못한 오류가 나오면 다음 STEP으로 넘어가기 전에 원인을 확인한다.

**5) 선택 시연**

<details>
<summary>참조 중인 학생 삭제 거절 / 다른 제약조건 증빙</summary>

id=1인 학생은 수강 테이블에서 참조 중이므로 DELETE도 거절된다. SAVEPOINT로 실험의 경계를 만들고 `ROLLBACK TO`로 되돌린 뒤 `RELEASE`로 종료한다.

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

INSERT와 DELETE 각각 오류, 학생 15명·수강 26건, FK 위반 0행이 예상 결과다. 중복 PK, NOT NULL, UNIQUE, CHECK 위반과 FK를 끈 연결의 실험은 증빙 화면으로 설명한다.

[제약조건 실험 화면](../results/screenshots/01-integrity.png) · [FK 연결별 증빙](../results/screenshots/02-fk-connection.png) · [학습 노트 5장](mission_study.md#5장-pk--fk-와-무결성-엑셀과-db-의-차이)

</details>

## STEP 4. 기본 SQL 조회

**1) 설명 화면** · [S03-1 · SQL로 요청하기][s03-1] → [가이드 5장 · SQL 한 문장이 결과가 되기까지][f5]

**2) 핵심 설명**

- **S03-1** · 질문 → SQL → DBMS → 결과 표. 찾는 방법이 아니라 **필요한 것**을 적는다.
- **가이드 5장** · 그림 아래쪽의 `Q01 문장 해부`로 스크롤한다. `SELECT`는 보여 줄 열, `FROM`은 대상 표, `WHERE`는 조건, `ORDER BY`는 정렬 기준이다.
- 마지막 흐름 **15행 → 3행 → 이름순**을 예고하고 그대로 실행한다.

**3) 실제 시연** · 원본 Q01, 중등 2학년 학생 목록이다.

```sql
SELECT id, name, school, school_level, grade
FROM student
WHERE school_level = '중등' AND grade = 2
ORDER BY name;
```

**4) 확인할 결과** · **배현우 · 이서연 · 최유나 3명**. 그림 마지막 칸의 이름과 순서가 같다.

**5) 선택 시연**

<details>
<summary>Q02 점수 상위 5건 및 Q03·Q04</summary>

```sql
SELECT id, enrollment_id, exam_date, point
FROM score
ORDER BY point DESC
LIMIT 5;
```

98·97·95·94·93점 5건이 예상 결과다. `DESC`는 내림차순, `LIMIT`은 최대 행 수를 지정한다.

[Q01](../results/screenshots/Q01.png) · [Q02](../results/screenshots/Q02.png) · [Q03 이름 검색](../results/query_results.md#q03-성이-김인-학생-검색) · [Q04 날짜 조건](../results/query_results.md#q04-2026-10-01-이후-시험-기록-최신순)

</details>

## STEP 5. JOIN

**1) 설명 화면** · [S03-2 · JOIN은 키를 따라간다][s03-2] → [S03-3 · INNER와 LEFT][s03-3]

**2) 핵심 설명**

- **S03-2** · 주황 선 ① `student.id = enrollment.student_id` → ② `enrollment.course_id = course.id`를 따라간다. STEP 2에서 나눈 표를 STEP 3의 키로 다시 잇는 과정이다. **여기서 Q05를 먼저 실행한다.**
- **S03-3** · 문태양은 수강이 0건이다. INNER JOIN은 짝이 있는 행만 남기므로 문태양이 사라지고, LEFT JOIN은 왼쪽인 학생을 모두 남기므로 수업 자리에 NULL이 나온다. STEP 1에서 본 **동그라미(0개 가능)** 가 이 경우다.

**3) 실제 시연** · S03-2를 설명한 뒤 원본 Q05를 실행한다.

```sql
SELECT s.name AS student_name, c.course_name, c.weekday
FROM student s
INNER JOIN enrollment e ON e.student_id = s.id
INNER JOIN course c     ON c.id = e.course_id
ORDER BY s.id, c.id;
```

S03-3을 설명한 뒤 같은 조건의 INNER JOIN과 LEFT JOIN을 비교한다.

```sql
SELECT COUNT(*) AS rows, COUNT(DISTINCT s.id) AS students
FROM student s INNER JOIN enrollment e ON e.student_id = s.id;
SELECT COUNT(*) AS rows, COUNT(DISTINCT s.id) AS students
FROM student s LEFT JOIN enrollment e ON e.student_id = s.id;
SELECT s.id, s.name, e.id AS enrollment_id
FROM student s LEFT JOIN enrollment e ON e.student_id = s.id
WHERE s.id = 15;
```

**4) 확인할 결과**

- Q05는 26행이며 첫 두 행이 S03-2의 결과표(김민준의 두 수업)와 같다.

| 방식 | 결과 행 | 학생 | 문태양 |
|---|---|---|---|
| INNER JOIN | **26** | **14** | 없음 |
| LEFT JOIN | **27** | **15** | `enrollment_id`가 NULL인 1행 |

- **행 수는 학생 수가 아니다.** 결과 한 행은 수강 한 건이라 두 수업을 듣는 김민준은 2행이다. LEFT JOIN의 27행은 수강 26건에 문태양 1행을 더한 것이다.
- S03-3의 2행/3행은 학생 13~15번만 본 결과이고, 26행/27행은 전체 학생의 결과다.

**5) 선택 시연**

<details>
<summary>Q08 수강 신청이 없는 학생 찾기 및 Q06·Q07·Q09</summary>

```sql
SELECT s.id, s.name, s.school
FROM student s
LEFT JOIN enrollment e ON e.student_id = s.id
WHERE e.id IS NULL;
```

`WHERE e.id IS NULL`로 짝이 없는 학생을 찾으며 문태양 1행이 예상 결과다.

[Q05](../results/screenshots/Q05.png) · [JOIN 비교](../results/screenshots/03-join-comparison.png) · [Q08](../results/screenshots/Q08.png) · [Q06 과목·강사](../results/screenshots/Q06.png) · [Q07 성적표](../results/screenshots/Q07.png) · [Q09 수강생이 없는 수업](../results/screenshots/Q09.png) · [가이드 6장 JOIN][g6]

</details>

## STEP 6. 집계와 서브쿼리

**1) 설명 화면** · [가이드 7장 · 묶어서 세고, 묶은 결과를 거르기][f7] → [가이드 8장 · 안쪽 질문을 먼저 풀기][f8]

**2) 핵심 설명**

- **가이드 7장** · 그림 아래쪽의 `학생별 평균, 80점 이상만 (Q11)`으로 스크롤한다. **① 묶기(GROUP BY) → ② 계산(AVG) → ③ 조건 적용(HAVING)** 순서로 짚는다. 임건우는 평균 79.5점이라 ③에서 탈락한다. **여기서 Q11을 먼저 실행한다.**
- **가이드 8장** · 주황 상자인 안쪽 질문이 먼저 **숫자 하나(80.0)** 가 되고, 파란 상자인 바깥 질문이 그 값과 비교한다.
- 이 순서는 이해를 위한 논리적 순서다. 엔진의 실제 실행 계획은 STEP 7에서 확인한다.

**3) 실제 시연** · 먼저 묶기와 계산까지만 한 결과를 보고, 이어서 원본 Q11로 조건을 적용한다.

```sql
SELECT s.name, COUNT(sc.id) AS exam_count, SUM(sc.point) AS total,
       AVG(sc.point) AS avg_point
FROM student s JOIN enrollment e ON e.student_id = s.id
JOIN score sc ON sc.enrollment_id = e.id
GROUP BY s.id, s.name
ORDER BY avg_point DESC;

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

가이드 8장을 설명한 뒤 안쪽 질문만 실행하고, 이어서 원본 Q14를 실행한다.

```sql
SELECT AVG(point) AS average FROM score;

SELECT s.name AS student_name, c.course_name, sc.point
FROM score sc
INNER JOIN enrollment e ON e.id = sc.enrollment_id
INNER JOIN student s    ON s.id = e.student_id
INNER JOIN course c     ON c.id = e.course_id
WHERE sc.point > (SELECT AVG(point) FROM score)
ORDER BY sc.point DESC
LIMIT 10;
```

**4) 확인할 결과**

- **Q11** · 조건 적용 전 **14그룹** → 적용 후 **6명**(이서연 91.3, 오서현 90.3, 홍지민 89.0, 장예린 88.5, 김민준 83.7, 정도윤 80.3). 임건우 79.5점은 첫 결과에만 있다.
- **Q14** · 안쪽 결과 **80.0**, 최종 **10건(98~88점)**. `>`이므로 80점 자체는 제외한다.

시간이 부족하면 첫 번째 쿼리 대신 [Q11 중간 집계 화면](../results/screenshots/Q11-steps.png)을 보여 주고 원본 Q11과 Q14만 실행한다.

**5) 선택 시연**

<details>
<summary>Q11·Q14 중간 건수 확인 및 Q10·Q12·Q13</summary>

Q11에서 연결되는 시험 기록은 30건, 학생은 14명이다.

```sql
SELECT COUNT(sc.id) AS joined_exams, COUNT(DISTINCT s.id) AS students_with_scores
FROM student s JOIN enrollment e ON e.student_id = s.id
JOIN score sc ON sc.enrollment_id = e.id;
```

Q14는 30건·총점 2,400점·평균 80점, 평균 초과 16건이며 JOIN 후에도 16건이다. `LIMIT 10`이 그중 상위 10건을 남긴다.

```sql
SELECT COUNT(*) AS exams, SUM(point) AS total, AVG(point) AS average FROM score;
SELECT COUNT(*) AS above_average FROM score
WHERE point > (SELECT AVG(point) FROM score);
SELECT COUNT(*) AS joined_rows
FROM score sc JOIN enrollment e ON e.id = sc.enrollment_id
JOIN student s ON s.id = e.student_id JOIN course c ON c.id = e.course_id
WHERE sc.point > (SELECT AVG(point) FROM score);
```

[Q11](../results/screenshots/Q11.png) · [Q14 중간 검증](../results/screenshots/Q14-steps.png) · [Q14](../results/screenshots/Q14.png) · [Q10 수업별 수강생](../results/screenshots/Q10.png) · [Q12 강사별 집계](../results/screenshots/Q12.png) · [Q13 학교별 학생](../results/screenshots/Q13.png) · [Q11·Q14 단계별 해설](mission_study.md#9장-복잡한-쿼리-단계별-해설)

</details>

## STEP 7. 인덱스

**1) 설명 화면** · [가이드 8장 · 색인이 있으면 찾는 길이 달라집니다][f8i]

**2) 핵심 설명**

- **SCAN과 SEARCH** · 검은 칸이 읽은 행이다. SCAN은 처음부터 끝까지 읽고, SEARCH는 색인에서 위치를 찾아 이동한다. 인덱스는 책의 찾아보기와 같은 역할이다.
- **주황 상자** · 이 DB의 `student_id`에는 **이미 색인이 있었다.** `UNIQUE (student_id, course_id)`가 자동 인덱스를 만들고, 첫 열이 `student_id`라 이 검색에도 쓰인다.
- 그래서 이번 시연은 SCAN이 SEARCH로 바뀌는 장면이 아니라, **사용하는 인덱스가 바뀌는지** 확인하는 장면이다.

**3) 실제 시연** · 실행 계획 확인 → 원본 Q15로 인덱스 생성 → 같은 계획 재확인.

```sql
EXPLAIN QUERY PLAN SELECT * FROM enrollment WHERE student_id = 5;
CREATE INDEX IF NOT EXISTS idx_enrollment_student_id ON enrollment (student_id);
EXPLAIN QUERY PLAN
SELECT * FROM enrollment WHERE student_id = 5;
PRAGMA index_list('enrollment');
```

**4) 확인할 결과**

| 시점 | 검색 방식 | 사용한 인덱스 |
|---|---|---|
| 생성 전 | SEARCH | `sqlite_autoindex_enrollment_1` (UNIQUE가 만든 자동 인덱스) |
| 생성 후 | SEARCH | `idx_enrollment_student_id` (직접 만든 명시적 인덱스) |

목록에는 두 인덱스가 모두 있다. 역할이 겹칠 수 있고, 인덱스는 저장 공간과 갱신 비용이 든다. **실행 계획만 확인했으며 속도 향상은 측정하지 않았다.** SQLite 버전에 따라 선택하는 계획이 다를 수 있으므로 실제 출력으로 설명한다.

**5) 선택 시연**

<details>
<summary>자동 인덱스의 열 순서, SCAN 사례, 조회 결과</summary>

```sql
PRAGMA index_list('enrollment');
PRAGMA index_info('sqlite_autoindex_enrollment_1');
EXPLAIN QUERY PLAN SELECT * FROM enrollment WHERE course_id = 3;
SELECT * FROM enrollment WHERE student_id = 5;
```

자동 인덱스는 `student_id`, `course_id` 순서다. 첫 열이 아닌 `course_id`만으로 찾으면 그림의 표처럼 SCAN이 나온다. 학생 5번의 수강은 2건(id 9, 10)이다.

[생성 전](../results/screenshots/Q15-before.png) · [생성 후](../results/screenshots/Q15.png) · [인덱스 목록](../results/screenshots/Q15-after.png) · [Q15 해설](mission_study.md#q15-인덱스-생성-전후)

</details>

## STEP 8. UPDATE 및 DELETE

**1) 설명 화면** · [가이드 9장 · 고치고 지우기 전에 확인하기][f9]

**2) 핵심 설명**

- **안전한 순서** · ① 대상 조회 → ② `WHERE`를 붙여 변경 → ③ 영향 행 수 확인 → ④ 다시 조회. 아래 SQL도 같은 순서다.
- **WHERE 비교** · `WHERE id = 7`이면 1행, `WHERE`가 없으면 30행 전부가 바뀐다. `WHERE` 없는 변경은 그림으로만 설명하고 **실행하지 않는다.**
- **변경 대상** · Q16은 7번 점수 한 건, Q17은 15번이면서 **수강 신청이 없는** 학생이다. STEP 5의 문태양이다.

**3) 실제 시연** · 원본 Q16 점수 정정을 실행한다. `changes()`는 직전 변경의 영향 행 수다.

```sql
SELECT id, point FROM score WHERE id = 7;
UPDATE score SET point = 62 WHERE id = 7;
SELECT changes() AS updated_rows;
SELECT id, point FROM score WHERE id = 7;
```

원본 Q17 학생 삭제를 실행하고 FK 위반이 없는지 확인한다.

```sql
SELECT COUNT(*) AS student_count_before FROM student;
DELETE FROM student
WHERE id = 15
  AND id NOT IN (SELECT student_id FROM enrollment);
SELECT changes() AS deleted_rows;
SELECT COUNT(*) AS student_count_after FROM student;
PRAGMA foreign_key_check;
```

**4) 확인할 결과**

| 쿼리 | 변경 전 | 변경 후 | 영향 행 수 |
|---|---|---|---|
| Q16 UPDATE | 58점 | **62점** | 1 |
| Q17 DELETE | 15명 | **14명** | 1 |

`foreign_key_check`는 **0행**이다. 수강 기록이 없는 학생이라 STEP 3과 달리 삭제가 허용됐고, 남은 관계도 깨지지 않았다.

**5) 선택 시연**

<details>
<summary>최종 상태 확인 및 다시 시연하기</summary>

```sql
PRAGMA foreign_keys;
```

이 연결의 FK 검사가 끝까지 1인지 확인한다. 다시 시연할 때는 `.quit`으로 종료하고 STEP 0의 새 연결부터 스키마와 샘플 데이터를 다시 로딩한다.

[Q16](../results/screenshots/Q16.png) · [Q17](../results/screenshots/Q17.png) · [최종 FK 및 재실행 검증](../results/screenshots/04-final-state.png) · [학습 및 문제 해결 기록](mission_study.md#10장-학습-및-문제-해결-기록)

</details>

## 마지막 정리

**1) 설명 화면** · [S04-2 · AI가 써 준 SQL 확인하기][s04-2] → [S04-3 · 처음의 ERD로][s04-3] → [가이드 10장 · 전체 관계도][f10]

**2) 핵심 설명** · 새 기술을 더하지 않고 지금까지 본 것을 하나의 구조로 연결한다.

- **S04-2** · STEP 5의 문태양 사례다. SQL이 오류 없이 실행돼도 14명만 나오면 "모든 학생"의 답이 아니다. ERD의 동그라미를 알면 빠진 한 명을 알아챌 수 있다.
- **S04-3** · 처음 본 ERD에 PK, FK, JOIN 경로가 채워졌다. 표로 **나누고**(STEP 1·2), 키로 **연결하고**(STEP 3), 그 경로를 따라 **답을 찾았다**(STEP 4~6).
- **전체 관계도** · 시연한 순서대로 짚는다.

| 관계도 위치 | 시연에서 확인한 것 |
|---|---|
| ① SQL 파일 3개 | 스키마(STEP 1), 샘플 데이터(STEP 2), 쿼리(STEP 4~8) |
| ② 실행 방법과 SQLite | `sqlite3`로 접속(STEP 0), 규칙 검사(STEP 3) |
| ③ 6개 표와 화살표 | 테이블 6개, 1:N 관계 5개(STEP 1), 부모 → 자식 입력(STEP 2) |
| ④ 질문 유형 | 조회(4) · JOIN(5) · 집계(6) · 서브쿼리와 색인(6·7) · 수정과 삭제(8) |

**숫자 구분** · S04-2의 학생 15명·27행과 관계도의 student 15행은 **초기 데이터 기준**이다. STEP 8에서 문태양을 삭제했으므로 지금 연결의 학생은 14명이다. 관계도의 `student_mgmt.db`와 Python 스크립트는 결과물의 실행 사례이며, 시연에서는 메모리 DB와 `sqlite3`만 사용했다.

**마무리 문장** · "데이터베이스는 정보를 나누어 정리하고, 관계로 연결해, 필요한 답을 찾아내는 구조다."

**3) 종료** · SQLite CLI에서 연결을 닫는다. 메모리 DB는 함께 사라진다.

```sql
.quit
```

## 준비 환경 및 링크 검증 기록

### 시각화 중심 시연 검수 기록

2026-12-21 Windows에서 검수했다. SQL은 Python 3 내장 SQLite 3.50.4의 새 메모리 DB에서 실행했고, 웹 화면은 PC 폭 1440×900의 Chrome에서 실제 배포 페이지를 열어 확인했다.

| 검수 대상 | 실제 확인 결과 |
|---|---|
| 기본 시연 SQL | STEP 0~8의 기본 SQL을 한 연결에서 순서대로 실행, 문서의 예상 결과와 일치. 오류는 의도한 FK 거절 1건뿐임 |
| 선택 시연 포함 | STEP 2의 `.echo` 대체 입력을 제외한 선택 시연까지 순서대로 실행해도 이후 STEP이 정상 진행. 의도한 FK 거절 외 오류 없음 |
| 설명 화면 | 스토리 11개 화면의 제목과 가이드 그림 9개의 이동 위치 확인. 각 그림이 링크를 연 화면에 나타남 |
| 링크 | 문서의 배포 페이지 30개와 GitHub·외부 링크 응답 확인, 문서 내부 링크 및 앵커 확인 |
| 기존 자료 | 이전 안내서의 SQL·CLI 명령을 기본 또는 선택 시연으로 보존. SQL 파일, 스크립트, 실행 결과, 스크린샷, 학습 노트는 변경하지 않음 |

**미검증** · 이번 구성의 `sqlite3` CLI 연속 실행(`.read`, `.mode` 등 점 명령 포함)과 준비 스크립트 재실행은 하지 않았다. 점 명령은 아래 이전 검수에서 사용한 것과 같다. 교육장 Mac의 최종 시연과 실제 발표 시간도 미검증이며, 표기한 15분은 설명 분량과 실행 횟수로 잡은 목표 시간이다.

**기존 그림으로 부족한 부분** · 새 화면은 만들지 않고 말로 보완한다.

| STEP | 부족한 점 | 시연에서의 보완 | 개선안 |
|---|---|---|---|
| 2 | 부모 → 자식 **입력 순서**를 보여 주는 그림이 없음 | S01-1 ERD의 1쪽 → N쪽으로 설명 | 6개 표에 입력 순서 번호를 표시한 ERD |
| 7 | 인덱스 **생성 전후**를 나란히 비교한 그림이 없음 | 결과 표와 실제 실행 계획으로 설명 | 자동 인덱스 → 명시적 인덱스 전후 비교 그림 |
| 0, 정리 | 그림은 `student_mgmt.db` 파일 기준, 시연은 메모리 DB | 저장 위치의 차이를 말로 구분 | 파일 DB와 메모리 DB 구분 표시 |

### 이전 시연 절차의 CLI 검수 기록

시각화 중심으로 재구성하기 전의 안내서를 검수한 기록이다. 2026-12-20 Windows의 Git Bash 5.3.9 및 공식 휴대용 SQLite CLI 3.55.0으로 검수했다. 검수용 CLI는 공식 배포 파일의 SHA3-256을 확인하여 임시 폴더에서만 사용했다. 교육장 Mac의 시연에는 기본 `sqlite3`를 사용한다.

| 검수 대상 | 실제 확인 결과 |
|---|---|
| 준비 스크립트 | `bash -n` 성공, Python 명령이 없는 PATH에서 2회 연속 `[DONE]` 확인. SQLite CLI 부재 및 원본 SQL 오류를 모의한 실패 경로에서 정상 완료 메시지가 나오지 않음 |
| 데이터 보호 | 사용자 DB가 있는 격리 복사본에서 반복 실행 전후 파일 해시 일치, 준비 스크립트는 새 메모리 DB를 종료 |
| 직접 시연 | STEP 0~8의 모든 SQL·CLI 코드 블록을 한 SQLite 연결에서 순서대로 실행, 결과 비교 완료. 예상 FK 오류 2건 이후에도 STEP 8까지 실행 및 롤백 후 초기 행 수 확인 |
| 조회·집계·인덱스 | JOIN 26/27행, Q11 14그룹 → 6그룹, Q14 30건·2,400점·평균 80점·초과 16건·상위 10건, Q15 자동/명시적 인덱스 SEARCH 관찰 |
| 변경·초기화 | Q16 58 → 62점, Q17 15 → 14명, 각각 변경 1행, 최종 FK 위반 0행. 새 연결은 빈 DB이고 스키마·샘플 재적용 후 58점·15명 확인 |
| 링크·산출물 | 실제 GitHub Pages의 스토리 8개 화면 ID와 가이드 9개 장 제목 확인. 기존 SQL, 실행 결과 텍스트, PNG 27개, 학습 노트, Python 스크립트 보존 |

예상 FK 오류가 있는 SQL 블록을 일괄 입력으로 검수했을 때 CLI 종료 코드는 1이었지만 `.bail off` 상태에서 이후 명령과 `.quit`까지 완료됐다. 이는 예상 오류를 포함한 검수 결과이다. 준비 스크립트의 전체 쿼리 사전 검증은 오류 없이 종료됐다.

실제 교육장 Intel iMac/macOS 및 기본 Bash 3.2에서의 현장 실행은 미검증이다. 사용한 셸 구문은 Bash 3.2에서 지원되는 기능으로 구성했으며, 당시 표기한 14분은 시연 목표 시간이다. [SQLite 공식 CLI 문서](https://sqlite.org/cli.html)

## 원고 및 그림 참고 자료

배포 화면에 사용된 기존 원고 및 시각 자료를 참조할 수 있다.

| 자료 | 원고 및 그림 |
|---|---|
| 미션 스토리 | [Scene 01 원고][story1] · [Scene 02 원고][story2] · [Scene 03 원고][story3] · [Scene 04 원고][story4] |
| 학습 가이드 전체 장 | [1장][g1] · [2장][g2] · [3장][g3] · [4장][g4] · [5장][g5] · [6장][g6] · [7장][g7] · [8장][g8] · [9장][g9] · [10장][g10] |
| 학습 가이드 1~3장 | [1장 원고][g1-source] · [2장 원고][g2-source] · [3장 원고][g3-source] · [DBMS/SQLite 그림][v1] · [ERD 그림][v2] · [N:M 그림][v3] |
| 학습 가이드 4~6장 | [4장 원고][g4-source] · [5장 원고][g5-source] · [6장 원고][g6-source] · [FK 검사 그림][v4] · [SQL 그림][v5] · [JOIN 비교 그림][v6] |
| 학습 가이드 7~9장 | [7장 원고][g7-source] · [8장 원고][g8-source] · [9장 원고][g9-source] · [집계 그림][v7] · [서브쿼리 그림][v8s] · [인덱스 그림][v8i] · [수정·삭제 그림][v9] |
| 학습 가이드 10장 | [10장 원고][g10-source] · [PC 전체 관계도][v10] |

[b4]: https://github.com/hyun02063185-AX-beginner/Codyssey_B4-1/blob/main/docs/peer-review.md
[s01-1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=01&screen=1
[s01-2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=01&screen=2
[s02-1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=02&screen=1
[s02-2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=02&screen=2
[s02-3]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=02&screen=3
[s03-1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=03&screen=1
[s03-2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=03&screen=2
[s03-3]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=03&screen=3
[s04-1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=04&screen=1
[s04-2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=04&screen=2
[s04-3]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/story?scene=04&screen=3
[g1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/01-database-basics
[g2]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/02-data-modeling
[g3]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/03-keys-relations
[g4]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/04-data-integrity
[g5]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/05-sql-queries
[g6]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/06-sql-joins
[g7]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/07-group-aggregation
[g8]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/08-subquery-index
[g9]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/09-update-delete
[g10]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/10-database-overview
[f1]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/01-database-basics#%EA%B7%B8%EB%A6%BC-%EC%9D%BD%EB%8A%94-%EB%B2%95
[f4]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/04-data-integrity#%EA%B7%B8%EB%A6%BC%EC%9C%BC%EB%A1%9C-%EB%B3%B4%EA%B8%B0
[f4s]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/04-data-integrity#sqlite%EC%9D%98-%EC%99%B8%EB%9E%98%ED%82%A4-%EA%B2%80%EC%82%AC%EB%8A%94-%EC%97%B0%EA%B2%B0%EB%A7%88%EB%8B%A4-%EC%BC%AD%EB%8B%88%EB%8B%A4
[f5]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/05-sql-queries#%EA%B7%B8%EB%A6%BC%EC%9C%BC%EB%A1%9C-%EB%B3%B4%EA%B8%B0
[f7]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/07-group-aggregation#%EA%B7%B8%EB%A6%BC%EC%9C%BC%EB%A1%9C-%EB%B3%B4%EA%B8%B0
[f8]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/08-subquery-index#%EA%B7%B8%EB%A6%BC%EC%9C%BC%EB%A1%9C-%EB%B3%B4%EA%B8%B0
[f8i]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/08-subquery-index#%EA%B7%B8%EB%A6%BC-%EC%9D%BD%EB%8A%94-%EB%B2%95-%EC%84%9C%EB%B8%8C%EC%BF%BC%EB%A6%AC
[f9]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/09-update-delete#%EA%B7%B8%EB%A6%BC%EC%9C%BC%EB%A1%9C-%EB%B3%B4%EA%B8%B0
[f10]: https://hyun02063185-ax-beginner.github.io/codyssey-mission-tech-glossary/#/missions/main-M11/guide/10-database-overview#%EA%B7%B8%EB%A6%BC%EC%9C%BC%EB%A1%9C-%EB%B3%B4%EA%B8%B0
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
[g10-source]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/10-database-overview.md
[v5]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v05-sql-queries.svg
[v10]: https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/assets/v10-database-overview-wide.svg
