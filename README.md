# Codyssey B6-1 : 학생 정보 관리 데이터베이스

공부방의 **학생 · 수강 · 시험 성적**을 관리하는 SQL 데이터베이스를 설계하고, 샘플 데이터 입력부터 핵심 쿼리 17개까지 직접 작성한 실습 결과물입니다.
백엔드 프레임워크 없이 **SQLite + SQL**만 사용했고, 모든 데이터는 **가상 데이터**입니다.

## 0. Quick Start — 환경 준비 및 시연 시작

교육장 Intel iMac(macOS, 관리자 권한 없음)은 주기적으로 초기화됩니다. Mac 터미널에서 저장소를 다시 복제하고 준비 스크립트를 실행합니다.

```bash
git clone https://github.com/hyun02063185-AX-beginner/Codyssey_B6-1.git
cd Codyssey_B6-1
bash scripts/prepare-demo.sh
```

이미 저장소가 있다면 폴더에서 준비 스크립트만 다시 실행합니다. `[DONE] 시연 준비 완료`가 나오면 안내된 다음 명령으로 [동료평가 시연 안내서](docs/peer-review.md)를 시작합니다.

```bash
sqlite3 -init /dev/null :memory:
```

### 준비 스크립트에서 자동 수행하는 작업

| 검증 대상 | 자동 수행 항목 | 관련 STEP |
|---|---|---|
| 실행 환경 | Mac 기본 SQLite CLI 실행 가능 여부 및 버전 확인 | [0](docs/peer-review.md#step-0-데이터베이스와-sqlite) |
| 초기 DB | 메모리 DB의 스키마·샘플 SQL 로딩, 테이블 6개와 초기 행 수 확인 | [1](docs/peer-review.md#step-1-테이블-설계), [2](docs/peer-review.md#step-2-데이터-분리-및-입력) |
| 무결성 | FK 활성화, 선언 5개 및 초기·최종 위반 0건 | [3](docs/peer-review.md#step-3-pkfk-및-무결성) |
| 쿼리 | 원본 Q01~Q17 순차 실행, Q16·Q17 변경 후 결과 확인 | [4~8](docs/peer-review.md#step-4-기본-sql-조회) |

모든 사전 검증은 기본 SQLite CLI의 새 메모리 DB에서 수행하며, 종료 시 사라집니다. 실제 시연은 STEP마다 [미션 스토리와 학습 가이드의 그림](docs/peer-review.md#발표-화면-순서)으로 먼저 설명하고, 위 명령으로 연 별도의 빈 메모리 DB에서 SQL을 직접 실행해 확인합니다. Python, 관리자 권한, Homebrew 및 추가 패키지 설치가 필요하지 않습니다.

## 동료평가 및 AI 평가 보완 자료

- [동료평가 시연 안내서 (시각화 설명 → SQL 실행 → 결과 검증, STEP 0~8, 약 15분)](docs/peer-review.md)
- [실제 실행 증빙 (Q01~Q17 및 무결성 실험 화면)](results/evidence.md)
- [전체 컬럼 데이터 타입 선택 이유](docs/mission_study.md#8장-데이터-타입-선택-이유)
- [복잡한 쿼리 해설 (Q11·Q14·Q15)](docs/mission_study.md#9장-복잡한-쿼리-단계별-해설)
- [학습 및 문제 해결 기록](docs/mission_study.md#10장-학습-및-문제-해결-기록)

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
│   ├── query_results.md     # 쿼리 + 설명 + 실행 결과 (자동 생성)
│   ├── evidence.md          # 평가 근거 및 화면 대응표
│   └── screenshots/         # 실제 실행 화면
├── docs/
│   ├── peer-review.md       # 동료평가 시연 안내서
│   └── mission_study.md     # 학습 노트 및 보완 해설
└── scripts/
    ├── run_all.sh           # 전체 실행 + 결과 문서 생성
    ├── prepare-demo.sh      # 교육장 Mac 시연 사전 검증
    ├── peer_review.py       # 자동 검증 및 실행 증빙 수집 보조 도구
    └── run_queries.py
```

## 4. 실행 방법

동료평가는 [Quick Start](#0-quick-start--환경-준비-및-시연-시작)에서 준비 검증을 완료하고 SQLite CLI로 [단계별 시연](docs/peer-review.md)을 진행한다.

Python은 자동 검증 및 기존 실행 증빙 수집을 위한 선택적인 보조 방법이다.

```bash
# 원본 SQL과 보조 실험을 메모리 DB에서 자동 검증
python3 -B scripts/peer_review.py --all

# 기존 결과 문서 재생성 (실습 전용 폴더에서만 실행)
./scripts/run_all.sh
```

> 기존 `run_all.sh` 및 `run_queries.py`는 같은 이름의 `student_mgmt.db`를 삭제하고 재생성한다. 사용자 데이터가 있는 폴더에서 실행하지 않는다. CLI 시연 및 `prepare-demo.sh`는 메모리 DB를 사용한다. SQLite 외래키 검사는 연결별 설정이므로 모든 SQL 파일 맨 위에서 `PRAGMA foreign_keys = ON;`을 설정한다.

기존 캡처 수집 방식은 [실제 실행 증빙의 재현 방법](results/evidence.md#재현-방법)을 참고한다.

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

각 쿼리의 설명, SQL 실행 결과 텍스트와 실제 실행 화면 캡처(Q01~Q17)는 [`results/query_results.md`](results/query_results.md) 에서 함께 볼 수 있다.

## 7. DB 전용 문법 (SQLite)

- `PRAGMA foreign_keys = ON;` : 외래키 검사 활성화
- `INTEGER PRIMARY KEY` : rowid 별칭으로 정수 키를 식별하며 생략 시 키 자동 할당
- `EXPLAIN QUERY PLAN` : 실행 계획 조회 (Q15)

## 8. 이 과제에서 이해한 것

- 엑셀과 DB의 차이는 데이터 양이 아니라 **테이블 사이의 관계를 표현하고 규칙(PK/FK/제약조건)으로 지킬 수 있다**는 점이다.
- N:M 관계는 연결 테이블(`enrollment`)을 두어 1:N 두 개로 푼다.
- JOIN 은 FK 로 연결된 데이터를 한 번에 꺼내는 방법이고, GROUP BY 는 그 결과를 묶어 집계하는 방법이다.
- FK 컬럼의 인덱스는 JOIN/조회에 유리하며, 복합 UNIQUE 자동 인덱스와 중복 가능성이 있다. [Q15 생성 전후 실행 계획](docs/mission_study.md#q15-인덱스-생성-전후)
