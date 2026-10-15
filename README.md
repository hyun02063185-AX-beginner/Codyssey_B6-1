# Codyssey B6-1 : 학생 정보 관리 데이터베이스

공부방의 **학생 · 수강 · 시험 성적**을 관리하는 SQL 데이터베이스를 설계하고, 샘플 데이터 입력부터 핵심 쿼리 17개까지 직접 작성한 실습 결과물입니다.
백엔드 프레임워크 없이 **SQLite + SQL**만 사용했고, 모든 데이터는 **가상 데이터**입니다.

## 1. 한눈에 보기

| 항목 | 내용 |
|---|---|
| 주제 | 학생 정보 관리 (학생 · 강사 · 과목 · 수업 · 수강 · 점수) |
| DB | SQLite 3 (파일 DB, 별도 서버 불필요) |
| 테이블 | 6개 (`student`, `teacher`, `subject`, `course`, `enrollment`, `score`) |
| 1:N 관계 | 5개 |
| 쿼리 | 17개 (요구사항 15개 이상) |

## 2. ERD

```mermaid
erDiagram
    TEACHER ||--o{ COURSE     : "담당"
    SUBJECT ||--o{ COURSE     : "과목"
    COURSE  ||--o{ ENROLLMENT : "수강생"
    STUDENT ||--o{ ENROLLMENT : "수강"
    ENROLLMENT ||--o{ SCORE   : "시험 결과"

    STUDENT {
        INTEGER id PK
        TEXT name "NOT NULL"
        TEXT email "UNIQUE"
        TEXT school
        TEXT school_level
        INTEGER grade
        DATE joined_at
    }
    TEACHER {
        INTEGER id PK
        TEXT name "NOT NULL"
        TEXT phone "UNIQUE"
    }
    SUBJECT {
        INTEGER id PK
        TEXT name "UNIQUE"
    }
    COURSE {
        INTEGER id PK
        TEXT course_name "NOT NULL"
        INTEGER subject_id FK
        INTEGER teacher_id FK
        TEXT weekday
    }
    ENROLLMENT {
        INTEGER id PK
        INTEGER student_id FK
        INTEGER course_id FK
        DATE enrolled_at
    }
    SCORE {
        INTEGER id PK
        INTEGER enrollment_id FK
        DATE exam_date
        INTEGER point
    }
```

### 관계 설명

- 강사 1명이 여러 수업을 담당한다. (`course.teacher_id` -> `teacher.id`)
- 과목 1개에 여러 수업이 있다. (`course.subject_id` -> `subject.id`)
- 학생과 수업은 N:M 관계이므로 **연결 테이블 `enrollment`** 로 풀었다. (`student` 1:N `enrollment` N:1 `course`)
- 수강 1건에 시험 점수가 여러 번 쌓인다. (`score.enrollment_id` -> `enrollment.id`)

### 제약조건

| 종류 | 적용 위치 |
|---|---|
| PK | 모든 테이블의 `id` |
| FK | `course` 2개, `enrollment` 2개, `score` 1개 |
| NOT NULL | `student.name`, `teacher.name`, `subject.name` 등 |
| UNIQUE | `student.email`, `teacher.phone`, `subject.name`, `enrollment(student_id, course_id)` |
| CHECK | 학년 1~3, 점수 0~100, 요일, 학교급 |

## 3. 폴더 구조

```
.
├── README.md
├── sql/
│   ├── 01_schema.sql        # 스키마 (CREATE TABLE)
│   ├── 02_sample_data.sql   # 샘플 데이터 (테이블당 10행 이상)
│   └── 03_queries.sql       # 핵심 쿼리 17개
├── results/
│   └── query_results.md     # 쿼리 + 설명 + 실행 결과 (자동 생성)
└── scripts/
    ├── run_all.sh           # 전체 실행 + 결과 문서 생성
    └── run_queries.py
```

## 4. 실행 방법

```bash
# 방법 1) 한 번에 실행: 새 DB 생성 -> 01 -> 02 -> 03 실행 -> results/query_results.md 생성
./scripts/run_all.sh

# 방법 2) sqlite3 CLI 로 직접 실행 (sqlite3 가 설치되어 있는 경우)
sqlite3 student_mgmt.db < sql/01_schema.sql
sqlite3 student_mgmt.db < sql/02_sample_data.sql
sqlite3 student_mgmt.db < sql/03_queries.sql
```

> SQLite 는 외래키 검사가 기본 OFF 라서 모든 SQL 파일 맨 위에 `PRAGMA foreign_keys = ON;` 을 넣었다.

## 5. 샘플 데이터

| 테이블 | 행 수 |
|---|---|
| student | 15 |
| teacher | 10 |
| subject | 10 |
| course | 12 |
| enrollment | 26 |
| score | 30 |

- `student` 15번(문태양)은 수강 신청이 없고, `course` 12번(영어 회화)은 수강생이 없다. LEFT JOIN 과 DELETE 실습을 위한 의도된 데이터다.

## 6. 쿼리 구성 (`sql/03_queries.sql`)

| 범주 | 쿼리 | 내용 |
|---|---|---|
| 기본 조회 | Q01~Q04 | WHERE, ORDER BY, LIMIT, LIKE |
| 조인 | Q05~Q09 | INNER JOIN 3개, LEFT JOIN 2개 |
| 집계 | Q10~Q13 | COUNT, SUM, AVG + GROUP BY (+HAVING) |
| 서브쿼리 | Q14 | 전체 평균보다 높은 점수 |
| 인덱스 | Q15 | CREATE INDEX + EXPLAIN QUERY PLAN |
| 수정 / 삭제 | Q16~Q17 | UPDATE, DELETE (변경 전후 조회 포함) |

각 쿼리의 설명과 실행 결과는 [`results/query_results.md`](results/query_results.md) 에서 볼 수 있다.

## 7. DB 전용 문법 (SQLite)

- `PRAGMA foreign_keys = ON;` : 외래키 검사 활성화
- `INTEGER PRIMARY KEY` : 자동 증가 키
- `EXPLAIN QUERY PLAN` : 실행 계획 조회 (Q15)

## 8. 이 과제에서 이해한 것

- 엑셀과 DB의 차이는 데이터 양이 아니라 **테이블 사이의 관계를 표현하고 규칙(PK/FK/제약조건)으로 지킬 수 있다**는 점이다.
- N:M 관계는 연결 테이블(`enrollment`)을 두어 1:N 두 개로 푼다.
- JOIN 은 FK 로 연결된 데이터를 한 번에 꺼내는 방법이고, GROUP BY 는 그 결과를 묶어 집계하는 방법이다.
- FK 컬럼에는 인덱스를 두면 JOIN/조회가 빨라진다.
