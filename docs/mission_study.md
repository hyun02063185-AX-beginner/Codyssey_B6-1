# 미션 학습 노트 : Codyssey B6-1 (데이터베이스와 SQL)

미션을 진행하며 궁금한 점을 질문하고 정리한 내용입니다. 동료 평가 때 이 노트를 따라 설명합니다.

## 목차

| 장 | 주제 | 상태 |
|---|---|---|
| 1 | ERD 한눈에 보기 (ERD 그림, PK/FK 표시, 기호 읽는 법) | 작성됨 |
| 2 | SQL 이란 무엇인가 / SQL 과 관계형 DB 의 장단점 | 작성됨 |
| 3 | 쿼리 (Query) 란 무엇인가 : 종류별 역할 | 작성됨 |
| 4 | JOIN : INNER JOIN 과 LEFT JOIN 의 차이 | 작성됨 |
| 5 | PK / FK 와 무결성, 엑셀과 DB 의 차이 | 작성됨 |
| 6 | 내 PC 에 SQLite 가 기본으로 있는 이유 / 실행 방법 | 작성됨 |
| 7 | JPA/ORM 으로 이어지는 학습, 이번 미션에서 제외된 범위 | 작성됨 |
| 8 | [전체 컬럼 데이터 타입 선택 이유](#8장-데이터-타입-선택-이유) | 보완됨 |
| 9 | [복잡한 쿼리 단계별 해설](#9장-복잡한-쿼리-단계별-해설) | 보완됨 |
| 10 | [학습 및 문제 해결 기록](#10장-학습-및-문제-해결-기록) | 보완됨 |

각 장의 구성: **질문 → 핵심 정리 → 우리 프로젝트와의 연결 → 동료에게 설명할 한 줄**

---

## 1장. ERD 한눈에 보기

### 질문
우리가 만든 데이터베이스는 어떤 모양이고, ERD 는 무엇인가?

### ERD 그림

![ERD](images/erd.png)

<details>
<summary>Mermaid 코드로 보기 (GitHub 에서 그림으로 렌더링됨)</summary>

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

</details>

### ERD 란?

**ERD (Entity Relationship Diagram, 개체 관계 다이어그램)** 는 데이터베이스에 **어떤 표(개체)가 있고, 표들이 서로 어떻게 연결되는지(관계)** 를 그린 **설계도**입니다.
건물을 짓기 전에 도면을 그리듯, 테이블을 만들기 전에 ERD 로 구조를 먼저 정합니다.

```
ERD (설계도)  ──▶  01_schema.sql (CREATE TABLE)  ──▶  실제 테이블
   그림으로 설계        SQL 로 옮김                      DB 안에 만들어짐
```

### 그림 읽는 법

| 표시 | 뜻 |
|---|---|
| 네모 상자 하나 | 테이블 하나 (예: `STUDENT`) |
| 상자 안의 줄 | 컬럼 (타입 / 이름 / 표시) |
| **PK** | Primary Key. 행 하나를 **유일하게 구분하는 번호** (예: 학생 번호 `id`) |
| **FK** | Foreign Key. **다른 표의 PK 를 가리키는 번호** (예: `enrollment.student_id` 는 `student.id` 를 가리킴) |
| NOT NULL | 비워 둘 수 없다 |
| UNIQUE | 같은 값이 두 번 들어갈 수 없다 |
| 선 `\|\|--o{` | 왼쪽 1 : 오른쪽 여러 개 (1:N). 선 끝의 `\|\|` 는 "반드시 1", `o{` 는 "0개 이상 여러 개" |

> PK 와 FK 를 왜 쓰는지는 5장에서 자세히 설명합니다.

### 우리 DB 한눈에 보기

| 테이블 | 한 줄 설명 | 연결 |
|---|---|---|
| `student` | 학생 정보 | 수강(`enrollment`)과 1:N |
| `teacher` | 강사 정보 | 수업(`course`)과 1:N |
| `subject` | 과목 | 수업(`course`)과 1:N |
| `course` | 수업 (어떤 과목을 누가 언제) | `subject_id`, `teacher_id` 로 과목과 강사를 가리킴 |
| `enrollment` | 수강 (어떤 학생이 어떤 수업을 듣는가) | `student_id`, `course_id` 로 학생과 수업을 가리킴 |
| `score` | 시험 점수 | `enrollment_id` 로 수강을 가리킴 |

#### 핵심 설계 : 학생과 수업은 N:M 이라서 `enrollment` 로 풀었다

```
학생 1명 ─▶ 여러 수업 수강
수업 1개 ─▶ 여러 학생 수강      → 이런 관계를 N:M(다대다) 이라고 한다.

      student ◀─1:N─ enrollment ─N:1─▶ course
                     (연결 테이블)

N:M 은 표 하나로 바로 표현할 수 없어서, 가운데에 연결 테이블을 두고 1:N 두 개로 나눈다.
```

- 점수는 학생이 아니라 **수강(enrollment)에 붙입니다.** "어떤 학생이 어떤 수업에서 받은 점수"가 정확히 표현되기 때문입니다.
- 같은 수업을 중복해서 수강하지 못하도록 `UNIQUE (student_id, course_id)` 를 걸었습니다.

### 우리 프로젝트와의 연결
- 이 ERD 를 그대로 옮긴 것이 `sql/01_schema.sql` 입니다.
- ERD 그림 파일은 `docs/images/erd.png`, 원본 코드는 `docs/images/erd.mmd` 입니다. (README 의 Mermaid 와 같은 내용)

### 동료에게 설명할 한 줄
> "ERD 는 DB 설계도입니다. 학생·수업·강사·과목·수강·점수 6개 표가 PK/FK 로 연결되어 있고, 학생과 수업의 다대다 관계는 수강 표를 가운데 두어 풀었습니다."

---

## 2장. SQL 이란 무엇인가

### 질문
SQL 이 무엇이고, 왜 쓰는가?

### 핵심 정리

**SQL (Structured Query Language, 구조화 질의 언어)** 은 **관계형 데이터베이스와 대화하는 표준 언어**입니다.
"데이터를 어떻게 찾아라"가 아니라 **"어떤 데이터가 필요하다"** 를 적으면, DB 가 알아서 찾아 줍니다. (선언형 언어)

```
  사람이 SQL 작성          DBMS (데이터베이스 관리 시스템)            저장된 데이터
  ┌──────────────┐        ┌──────────────────────────────┐        ┌──────────────┐
  │ SELECT name  │ ─────▶ │ 문법 확인 → 실행 방법 결정 → 실행 │ ─────▶ │ student.db   │
  │ FROM student │        │ (SQLite, MySQL, PostgreSQL…) │        │ 테이블들      │
  └──────────────┘        └──────────────────────────────┘        └──────────────┘
          ▲                                                              │
          └──────────────────────── 결과 (표 형태) ◀──────────────────────┘
```

#### 용어

| 용어 | 뜻 | 예 |
|---|---|---|
| 데이터베이스 (DB) | 관계와 규칙을 가진 데이터의 모음 | `student_mgmt.db` |
| DBMS | DB 를 만들고 관리하고 SQL 을 실행하는 프로그램 | SQLite, MySQL, PostgreSQL |
| 관계형 DB (RDBMS) | 데이터를 **표(테이블)** 와 그 사이의 **관계**로 저장하는 DB | 이번 과제 전체 |
| SQL | 위 DB 에게 일을 시키는 언어 | `SELECT`, `INSERT` … |

> SQL 은 **언어**, SQLite 는 그 언어를 알아듣고 실행하는 **프로그램(DBMS)** 입니다. 둘은 다른 것입니다.

#### SQL 의 종류 (하는 일 기준)

| 분류 | 하는 일 | 대표 문장 | 이 과제에서 |
|---|---|---|---|
| DDL (정의) | 테이블 구조를 만들고 바꾼다 | `CREATE`, `DROP`, `ALTER` | `01_schema.sql`, `CREATE INDEX` |
| DML (조작) | 데이터를 넣고 고치고 지운다 | `INSERT`, `UPDATE`, `DELETE` | `02_sample_data.sql`, Q16, Q17 |
| DQL (조회) | 데이터를 읽는다 | `SELECT` | Q01 ~ Q14 |
| DCL (제어) | 사용 권한을 준다/뺏는다 | `GRANT`, `REVOKE` | 사용하지 않음 (SQLite 는 권한 개념이 없음) |
| TCL (트랜잭션) | 여러 작업을 한 묶음으로 확정/취소 | `COMMIT`, `ROLLBACK` | 사용하지 않음 (스크립트가 내부에서 commit) |

> DQL 을 DML 에 포함해서 부르는 교재도 있습니다. 분류 기준이 책마다 조금 다를 수 있습니다.

#### 자주 쓰는 문장 한눈에

| 하고 싶은 일 | SQL | 우리 프로젝트 예 |
|---|---|---|
| 표 만들기 | `CREATE TABLE` | `student`, `course` … 6개 |
| 데이터 넣기 | `INSERT INTO` | 학생 15명 등 |
| 조회하기 | `SELECT … FROM … WHERE` | 중등 2학년 학생 (Q01) |
| 정렬 / 개수 제한 | `ORDER BY`, `LIMIT` | 점수 상위 5건 (Q02) |
| 표 연결하기 | `JOIN` | 학생 + 수업 + 점수 (Q07) |
| 묶어서 계산하기 | `GROUP BY` + `COUNT/SUM/AVG` | 수업별 수강생 수 (Q10) |
| 고치기 | `UPDATE` | 점수 정정 (Q16) |
| 지우기 | `DELETE` | 수강 없는 학생 삭제 (Q17) |
| 빨리 찾게 하기 | `CREATE INDEX` | `enrollment(student_id)` (Q15) |

#### 배경 지식
- 1970년대 IBM 연구에서 시작되어, 이후 ANSI/ISO 표준이 만들어졌습니다.
- 표준이 있지만 DB 마다 **조금씩 다른 문법(방언)** 이 있습니다. 예: 자동 증가 키는 SQLite 의 `INTEGER PRIMARY KEY`, MySQL 의 `AUTO_INCREMENT`. 그래서 이 과제는 DB 전용 문법에 주석으로 표시하도록 요구합니다.

#### 엑셀과 비교하면
| | 엑셀 | 관계형 DB + SQL |
|---|---|---|
| 데이터 모양 | 시트 하나에 모두 | 테이블로 나눠 저장 |
| 연결 | 복사/붙여넣기, VLOOKUP | 키(PK/FK)로 연결, JOIN |
| 규칙 | 아무 값이나 입력 가능 | 제약조건(FK, UNIQUE, CHECK)으로 차단 |
| 조작 방식 | 클릭 / 수식 | 명령(SQL)을 글로 작성 → 재현 가능 |

#### 장단점 : "SQL(언어)" 과 "관계형 DB(방식)" 은 나눠서 봐야 합니다

```
SQL            = DB 에게 일을 시키는 언어        → 말하는 방법의 장단점
관계형 DB       = 데이터를 표와 관계로 저장하는 방식 → 저장하는 방법의 장단점
```

##### A. SQL (언어) 의 장단점

| | 장점 | 설명 |
|---|---|---|
| 👍 | 표준 언어 | 한 번 배우면 SQLite, MySQL, PostgreSQL 등에서 기본 문법을 그대로 쓴다. |
| 👍 | 선언형 | "무엇을 원하는지"만 쓰면 DB 가 실행 방법을 정한다. 코드가 짧다. |
| 👍 | 읽기 쉬운 문법 | `SELECT … FROM … WHERE` 처럼 영어 문장에 가까워 배우기 쉽다. |
| 👍 | 한 언어로 다 한다 | 조회, 연결(JOIN), 집계(GROUP BY), 수정, 삭제를 같은 문법으로 처리한다. |
| 👍 | 재현 가능 | SQL 파일만 있으면 누구나 같은 DB 와 결과를 만들 수 있다. |

| | 단점 | 설명 |
|---|---|---|
| 👎 | DB 마다 방언이 있다 | 자동증가 키, 날짜 함수 등은 DB 마다 달라 그대로 옮기면 안 되는 경우가 있다. |
| 👎 | 복잡해지면 읽기 어렵다 | JOIN 이 여러 단계이거나 서브쿼리가 중첩되면 의도를 파악하기 어렵다. |
| 👎 | 쓰는 방식에 따라 속도가 다르다 | 같은 결과를 내는 쿼리라도 작성 방식에 따라 성능 차이가 날 수 있다. |
| 👎 | 절차 로직이 약하다 | 반복·복잡한 조건 처리는 SQL 만으로 쓰기 어려워 보통 프로그램 언어와 함께 쓴다. |

##### B. 관계형 DB (방식) 의 장단점

| | 장점 | 설명 |
|---|---|---|
| 👍 | 데이터 규칙을 지킨다 | PK/FK/UNIQUE/CHECK 로 잘못된 데이터 입력을 막는다. (무결성) |
| 👍 | 중복이 줄어든다 | 테이블을 나눠 한 곳에만 저장하므로 수정할 때 어긋나지 않는다. |
| 👍 | 관계를 표현한다 | 키로 표들을 연결해 "학생-수강-수업" 같은 관계를 그대로 담는다. |
| 👍 | 안정적이다 | 트랜잭션 등으로 여러 작업을 안전하게 처리한다. (SQLite 도 지원) |
| 👍 | 여러 프로그램이 공유 | 같은 구조의 데이터를 여러 앱이 함께 쓸 수 있다. |

| | 단점 | 설명 |
|---|---|---|
| 👎 | 구조를 미리 정해야 한다 | 테이블 구조(스키마)를 먼저 설계해야 하고, 나중에 바꾸면 기존 데이터와 쿼리를 함께 손봐야 한다. |
| 👎 | 맞지 않는 데이터가 있다 | 구조가 자주 바뀌거나 정해진 모양이 없는 데이터에는 다른 방식(NoSQL 등)이 더 맞을 수 있다. |
| 👎 | 아주 큰 규모의 분산이 어렵다 | 여러 서버로 나눠 저장하는 확장이 상대적으로 까다롭다. |
| 👎 | 연결 비용 | 표를 많이 연결(JOIN)하면 느려질 수 있어 인덱스 등 설계 신경이 필요하다. |
| 👎 | 코드와 모양이 다르다 | 프로그램의 객체와 표의 구조가 달라 연결 작업이 필요하다. (그래서 ORM 이 나옴) |

> 이 과제에서 체감한 것: **B 의 "규칙으로 데이터를 지키고 관계로 연결하는 힘"** (FK 가 잘못된 입력을 막음, N:M 을 enrollment 로 풂) 과 **A 의 "방언"** (SQLite 전용 문법에 주석을 다는 요구).
> 마지막 단점의 ORM 은 이후 학습(JPA/ORM) 주제로 이어집니다.

### 우리 프로젝트와의 연결
- 이 과제의 모든 결과물은 **SQL 파일 3개**(`01_schema`, `02_sample_data`, `03_queries`)로 이뤄져 있습니다.
- 같은 SQL 파일을 다시 실행하면 **언제든 똑같은 DB 와 결과**가 만들어집니다. (재현성)

### 동료에게 설명할 한 줄
> "SQL 은 데이터베이스에게 '이런 데이터를 만들어라/넣어라/보여줘라'라고 시키는 표준 언어이고, SQLite 같은 DBMS 가 그 명령을 실행합니다."

---

## 3장. 쿼리 (Query) 란 무엇인가 : 종류별 역할

> 문법 설명이 아니라 **"어떤 일을 해결하는 쿼리인가"** 를 정리한 장입니다. 실제 쿼리문과 결과는 작업 결과물(`sql/03_queries.sql`, `results/query_results.md`)을 보여 주며 설명합니다.

### 질문
쿼리가 무엇이고, 미션의 쿼리 17개는 각각 어떤 일을 하는가?

### 핵심 정리

**쿼리 (Query, 질의)** 는 데이터베이스에 보내는 **요청**입니다. 넓게는 SQL 문 전체를, 좁게는 **"조건에 맞는 데이터를 보여 달라"는 조회 요청**을 뜻합니다.

```
사람: "중등 2학년 학생을 이름순으로 보여줘"
   │  (SQL 로 작성)
   ▼
DB  : 조건에 맞는 행을 찾아서 → 표 형태의 결과로 돌려준다
```

#### 미션 쿼리 범주와 역할

| 범주 | 해결하는 일 (역할) | 사용하는 것 | 우리 쿼리 |
|---|---|---|---|
| 기본 조회 | 조건에 맞는 행을 **걸러서(필터)**, **정렬**하고, **개수를 제한**해서 본다 | WHERE, ORDER BY, LIMIT, LIKE | Q01 ~ Q04 |
| 조인 | **여러 표에 나뉘어 저장된 데이터를 한 번에 연결**해서 본다 (4장) | INNER JOIN, LEFT JOIN | Q05 ~ Q09 |
| 집계 | 행들을 **묶어서 개수·합계·평균**을 구한다 | COUNT, SUM, AVG, GROUP BY, HAVING | Q10 ~ Q13 |
| 서브쿼리 | 쿼리 **안에 다른 쿼리**를 넣어, 그 결과를 조건으로 쓴다 ("전체 평균보다 높은" 같은 비교) | (SELECT …) | Q14 |
| 인덱스 | 자주 찾는 컬럼에 **색인**을 만들어 **검색 속도**를 높인다 | CREATE INDEX | Q15 |
| 수정 / 삭제 | 이미 있는 데이터를 **고치거나 지운다** | UPDATE, DELETE | Q16, Q17 |

#### 범주별 한 줄 이해

- **기본 조회**: "원하는 행만, 원하는 순서로, 원하는 만큼"
- **집계**: 행 하나하나가 아니라 **그룹 단위 숫자**가 필요할 때 (예: 수업별 수강생 수, 강사별 평균 점수)
- **서브쿼리**: 비교 기준을 **먼저 계산**해야 할 때 (기준값을 직접 적지 않아도 DB 가 구해 준다)
- **인덱스**: 책 뒤의 **색인**과 같다. 전체를 훑지 않고 빨리 찾게 해 준다. 자주 검색·연결에 쓰이는 컬럼(FK 등)에 만들고, 모든 컬럼에 만들면 쓰기가 느려질 수 있어 필요한 곳에만 쓴다.
- **UPDATE / DELETE**: 되돌리기 어려운 작업이라 **조건(WHERE)을 반드시 확인**한다. 그래서 우리 쿼리는 실행 전/후를 함께 조회해 보여 준다.

#### 쿼리 문장 구성 순서 (개념만)

```
무엇을 보여줄까 (SELECT) → 어느 표에서 (FROM) → 어떤 조건으로 (WHERE)
→ 묶어서 (GROUP BY) → 묶은 결과를 걸러서 (HAVING) → 어떤 순서로 (ORDER BY) → 몇 개 (LIMIT)
```

### 우리 프로젝트와의 연결
- 요구사항: 쿼리 15개 이상 → **17개** 작성 (조회 4 / 조인 5 / 집계 4 / 서브쿼리 1 / 인덱스 1 / 수정·삭제 2)
- 각 쿼리 위에 "무엇을 확인하는 쿼리인지" 한 줄 설명을 붙였다. (미션 요구)
- UPDATE/DELETE 는 파일 마지막에 두어 앞쪽 조회 결과에 영향을 주지 않게 했다.

### 동료에게 설명할 한 줄
> "쿼리는 DB 에 보내는 요청입니다. 조건 조회, 표 연결(JOIN), 집계, 서브쿼리, 인덱스, 수정·삭제로 나눠 17개를 작성했고, 각각 해결하는 문제가 다릅니다."

---

## 4장. JOIN : INNER JOIN 과 LEFT JOIN 의 차이

### 질문
JOIN 은 왜 필요하고, INNER JOIN 과 LEFT JOIN 은 무엇이 다른가?

### 핵심 정리

**JOIN** 은 **FK 로 연결된 여러 표를 한 번에 이어서** 보는 방법입니다. 표를 나눠 저장했기 때문에(학생, 수강, 수업) 하나의 결과로 보려면 JOIN 이 필요합니다.

```
student ──(student.id = enrollment.student_id)──▶ enrollment ──(course_id = course.id)──▶ course
 학생 정보                                           연결 표                              수업 정보
                         └───────────── JOIN 으로 이어서 한 표로 보기 ─────────────┘
```

#### 차이는 "짝이 없는 행을 어떻게 다루는가"

| | INNER JOIN | LEFT JOIN |
|---|---|---|
| 결과 | **양쪽 모두에 짝이 있는 행만** | **왼쪽 표는 전부**, 짝이 없으면 오른쪽 값을 **NULL** 로 채움 |
| 짝 없는 행 | 결과에서 **사라진다** | 결과에 **남는다** (NULL) |
| 쓰는 때 | "연결된 것만 보고 싶다" | "연결이 없는 것까지 보고 싶다", "없는 것을 찾고 싶다" |

```
      왼쪽 표 (학생)          오른쪽 표 (수강)

  INNER JOIN :         [ 겹치는 부분 ]            → 짝이 있는 것만
  LEFT  JOIN :  [ 왼쪽 전체 ][겹치는 부분]          → 왼쪽은 다 나오고, 짝이 없으면 NULL
```

#### 실제 데이터로 비교 (우리 샘플 데이터)

- 문태양(15번) 학생은 **수강 신청이 하나도 없다.**
- 배현우(13번), 홍지민(14번)은 수강 신청이 있다.

**같은 조건에서 JOIN 종류만 바꿔 실행했을 때 (학생 13~15번)**

INNER JOIN 결과 : 문태양이 **빠진다** (2행)

| id | name | course_name |
|---|---|---|
| 13 | 배현우 | 파이썬 코딩 입문 |
| 14 | 홍지민 | 고등 수학 심화 |

LEFT JOIN 결과 : 문태양이 **남고 수업 칸이 NULL** (3행)

| id | name | course_name |
|---|---|---|
| 13 | 배현우 | 파이썬 코딩 입문 |
| 14 | 홍지민 | 고등 수학 심화 |
| 15 | 문태양 | **NULL** |

**전체 건수로 비교** : 학생 표와 수강 표를 연결했을 때

| JOIN | 결과 행 수 | 이유 |
|---|---|---|
| INNER JOIN | 26 | 수강 기록 26건과 짝이 있는 행만 |
| LEFT JOIN | 27 | 수강 기록이 없는 문태양 1행이 더 나옴 |

**반대 방향도 같다 : 수업 쪽에서 보면** (수업 11번, 12번)

| JOIN | 결과 |
|---|---|
| INNER JOIN | 고등 수학 심화(수강 3건)만 나오고, **영어 회화(수강생 없음)는 사라진다** |
| LEFT JOIN | 고등 수학 심화 3건 + **영어 회화(수강 기록 NULL) 1건**이 함께 나온다 |

#### LEFT JOIN 활용 : "없는 것 찾기"

LEFT JOIN 결과에서 **오른쪽 값이 NULL 인 행만 고르면**, 짝이 없는 행을 찾을 수 있습니다.
- Q08 : 수강 신청이 없는 학생 → 문태양
- Q09 : 수강생이 없는 수업 → 영어 회화

> INNER JOIN 으로는 이 질문에 답할 수 없습니다. 짝이 없는 행이 결과에서 먼저 사라지기 때문입니다.

#### 기억하는 방법
- **INNER** = 안쪽(교집합)만, **LEFT** = 왼쪽을 지킨다.
- "빠지면 안 되는 쪽"을 왼쪽에 놓고 LEFT JOIN 한다.
- 일부러 샘플에 **수강이 없는 학생**과 **수강생이 없는 수업**을 넣어 둔 이유가 이 차이를 보여 주기 위해서다.

### 우리 프로젝트와의 연결
- INNER JOIN : Q05, Q06, Q07 (학생-수강-수업, 수업-과목-강사, 성적표), Q14 안의 연결
- LEFT JOIN : Q08, Q09, Q10 (수강생 0명인 수업까지 포함해서 세기)
- 미션 요구 : INNER 2개 이상, LEFT 1개 이상 → 충족

### 동료에게 설명할 한 줄
> "INNER JOIN 은 짝이 있는 행만, LEFT JOIN 은 왼쪽 표를 전부 남기고 짝이 없으면 NULL 로 보여줍니다. 그래서 수강 신청이 없는 학생을 LEFT JOIN 으로 찾았습니다."

---

## 5장. PK / FK 와 무결성, 엑셀과 DB 의 차이

### 질문
PK 와 FK 는 무엇이고 왜 쓰는가? 엑셀과는 무엇이 다른가?

### 핵심 정리

#### PK (Primary Key, 기본키)
- **행 하나를 유일하게 구분하는 값.** 예: 학생 번호 `student.id`
- 규칙 : **중복될 수 없고 비어 있을 수 없다.**
- 목적 : 이름이 같은 학생(김민준 2명)이 있어도 **번호로 정확히 한 명을 가리키기 위해서.**

#### FK (Foreign Key, 외래키)
- **다른 표의 PK 를 가리키는 값.** 예: `enrollment.student_id` -> `student.id`
- 목적 :
  1. 표와 표를 **연결**한다. (JOIN 의 기준)
  2. **없는 값을 가리키지 못하게 막는다.** (참조 무결성)

```
student (부모)                    enrollment (자식)
┌────┬────────┐                  ┌────┬────────────┬───────────┐
│ id │ name   │ ◀──── FK ─────── │ id │ student_id │ course_id │
│ 1  │ 김민준 │                  │ 1  │ 1          │ 1         │
│ 2  │ 이서연 │                  └────┴────────────┴───────────┘
└────┴────────┘
  PK : 행을 구분                   FK : 부모의 PK 를 가리킴
```

- **부모(참조되는 표) 먼저, 자식(참조하는 표) 나중**에 데이터를 넣어야 한다. 그래서 `02_sample_data.sql` 은 student/teacher/subject -> course -> enrollment -> score 순서다.
- **1:N 관계** : 부모 1행에 자식 여러 행이 연결된다. (학생 1명 : 수강 여러 건)

#### 무결성이란? (데이터가 틀리지 않게 지키는 성질)

| 종류 | 뜻 | 우리 DB 에서 지키는 수단 |
|---|---|---|
| 개체 무결성 | 모든 행이 고유하게 구분된다 | PK |
| 참조 무결성 | 가리키는 대상이 실제로 존재한다 | FK |
| 도메인 무결성 | 값이 허용 범위 안에 있다 | NOT NULL, UNIQUE, CHECK |

#### 제약조건 한눈에

| 제약조건 | 의미 | 우리 DB 예 |
|---|---|---|
| PRIMARY KEY | 유일하고 비어 있지 않은 식별자 | 모든 표의 `id` |
| FOREIGN KEY | 다른 표의 PK 만 가리킬 수 있다 | `enrollment.student_id` |
| NOT NULL | 비워 둘 수 없다 | `student.name` |
| UNIQUE | 같은 값 두 번 불가 | `student.email`, `(student_id, course_id)` |
| CHECK | 조건을 만족해야 한다 | 점수 0~100, 학년 1~3 |

#### 직접 실행해서 확인한 것 (규칙이 잘못된 입력을 막는다)

| 시도 | 결과 |
|---|---|
| 없는 학생 번호(999)로 수강 신청 INSERT | `FOREIGN KEY constraint failed` |
| 수강 기록이 있는 학생(1번)을 DELETE | `FOREIGN KEY constraint failed` (자식이 가리키고 있어서) |
| 이미 있는 이메일로 학생 INSERT | `UNIQUE constraint failed: student.email` |
| 점수 150 INSERT | `CHECK constraint failed: point BETWEEN 0 AND 100` |
| `PRAGMA foreign_keys = ON` **없이** 없는 학생 번호(999) INSERT | **입력이 그대로 들어감** (SQLite 기본값은 FK 검사 OFF) |

> 마지막 줄이 SQLite 에서 `PRAGMA foreign_keys = ON;` 을 꼭 써야 하는 이유입니다.

#### 엑셀과 DB 의 차이 (확장)

한 시트에 다 적으면 이런 모양이 됩니다.

| 학생 | 학교 | 수업 | 강사 | 점수 |
|---|---|---|---|---|
| 김민준 | 한빛중 | 중등 수학 기초 | 박서준 | 88 |
| 김민준 | 한빛중 | 중등 영어 독해 | 김하늘 | 72 |
| 이서연 | 한빛중 | 중등 수학 기초 | 박서준 | 95 |

| 문제 | 엑셀(한 표) | 관계형 DB (표를 나눔) |
|---|---|---|
| 중복 | 학교, 강사 이름이 **행마다 반복** 저장된다 | 학생 정보는 `student` 에 **한 번만**, 연결은 번호(FK)로 |
| 수정 | 강사 이름이 바뀌면 **모든 행을 찾아 고쳐야** 하고 하나라도 놓치면 어긋난다 | `teacher` 에서 **한 곳만** 고치면 된다 |
| 잘못된 입력 | 없는 학생 이름, 150점도 **그냥 입력됨** | FK / CHECK 가 **입력을 막는다** |
| 관계 | 복사·VLOOKUP 으로 사람이 연결 | 키로 연결되어 **JOIN 으로 자동 조회** |
| 재현 | 클릭 작업은 기록이 남지 않는다 | SQL 파일로 **같은 결과를 다시 만든다** |

> 핵심 : 엑셀과 DB 의 차이는 **데이터가 많으냐**가 아니라 **테이블 사이의 관계를 표현하고 규칙으로 지킬 수 있느냐**입니다.

### 우리 프로젝트와의 연결
- PK 6개, FK 5개 관계(실제 FOREIGN KEY 선언 5개), NOT NULL/UNIQUE/CHECK 모두 `sql/01_schema.sql` 에 있다.
- FK 가 동작하는지 확인하는 실험은 보너스 과제("데이터 정합성 깨뜨려 보기")로도 이어진다.

### 동료에게 설명할 한 줄
> "PK 는 행을 구분하는 번호, FK 는 다른 표의 PK 를 가리키는 번호입니다. FK 덕분에 표가 연결되고 없는 값 입력이 막혀서, 엑셀과 달리 데이터가 어긋나지 않습니다."

---

## 6장. 내 PC 에 SQLite 가 기본으로 있는 이유

### 질문
왜 Mac 에는 `sqlite3` 가 설치하지 않았는데도 있는가?

### 핵심 정리

#### SQLite 란?
**서버가 없는 DB** 입니다. DB 엔진이 프로그램 안에 라이브러리로 들어 있고, 데이터는 **파일 하나**에 저장됩니다.

```
[ 서버형 DB : MySQL / PostgreSQL ]

  내 프로그램 ──(네트워크)──▶ DB 서버 프로세스 ──▶ 데이터 파일들
                              (설치·실행·계정 필요)


[ 내장형 DB : SQLite ]

  내 프로그램 ──(함수 호출)──▶ SQLite 라이브러리 ──▶ student_mgmt.db (파일 1개)
                              (서버 없음, 설치 불필요)
```

#### 왜 기본으로 들어 있나

| 구분 | 내용 | 근거 |
|---|---|---|
| 사실 | macOS 에는 `sqlite3` 명령과 SQLite 라이브러리가 포함되어 있다. | 이 PC 에서 `sqlite3 --version` -> 3.43.2 확인 |
| 사실 | SQLite 공식 사이트는 Apple 이 Mac 의 **많은(대부분일 수도 있는) 기본 앱**에서 SQLite 를 쓴다고 소개한다. iOS 기기에서도 쓴다. | [sqlite.org/famous](https://sqlite.org/famous.html) |
| 사실 | 서버 설치가 필요 없고 파일 1개로 동작해 **앱이 내부 데이터를 저장하기에 적합**하다. | SQLite 의 일반적 특징 |
| 해석 | 그래서 OS 와 기본 앱이 SQLite 를 쓰고, 개발·점검용 CLI 도 함께 제공된다고 이해할 수 있다. | Apple 의 공식 설명은 아님 |

> **정직하게 말하기**: Apple 이 왜 넣었는지에 대한 공식 설명은 찾지 못했습니다. "사실"과 "해석"을 구분해서 설명합니다.
> 버전은 macOS 버전에 묶여 있어 PC 마다 다를 수 있습니다.

#### 이 과제에 SQLite 를 고른 이유

| 기준 | SQLite | MySQL | PostgreSQL |
|---|---|---|---|
| 설치 | 맥에 이미 있음 | 설치 + 서버 실행 | 설치 + 서버 실행 |
| 실행 방식 | 파일 1개 | 서버 | 서버 |
| 권한 | **불필요** | 계정/권한 설정 | 계정/권한 설정 |
| 이번 환경 | **공용 PC(sudo 불가)에서도 바로 가능** | 설치 부담 | 설치 부담 |
| 과제 목적(SQL 모델링) | 충분 | 충분 | 충분 |

#### SQLite 에서 꼭 알아야 할 점
- **외래키 검사가 기본 OFF** -> 모든 SQL 파일 맨 위에 `PRAGMA foreign_keys = ON;`
- 접속할 때마다 다시 켜야 한다. (연결 단위 설정)
- 한계: 쓰기가 많고 동시 접속이 많은 서비스에는 서버형 DB 가 더 적합하다.

### 우리 프로젝트와의 연결 : 실행 방법 2가지

SQL 파일을 실행하는 방법은 두 가지이고, **결과는 같습니다.**

> 아래 기존 파일 DB 실행 방법은 실습 전용 폴더에서만 사용합니다. 스키마 스크립트는 기존 테이블을 삭제하고 자동 실행 스크립트는 `student_mgmt.db` 파일을 삭제 후 생성합니다. 동료평가는 [메모리 DB 시연 방법](peer-review.md#step-0-sqlite-환경-및-db-준비-1분)을 사용합니다.

```
방법 A. sqlite3 명령어로 직접 실행 (SQL 파일을 하나씩)
  sqlite3 student_mgmt.db < sql/01_schema.sql
  sqlite3 student_mgmt.db < sql/02_sample_data.sql
  sqlite3 -header -column student_mgmt.db < sql/03_queries.sql   → 터미널에 결과 출력

방법 B. scripts/run_all.sh → Python (scripts/run_queries.py)
  Python 내장 sqlite3 모듈로 같은 SQL 파일을 같은 순서로 실행
  + 쿼리별 결과를 모아 results/query_results.md 문서로 저장
```

- **방법 B 의 Python 은 위 `sqlite3` 명령어를 실행하는 것이 아닙니다.** Python 이 SQLite 라이브러리를 직접 호출합니다. 실행하는 SQL 파일과 순서는 같습니다.
- Python 은 SQL 을 대신하지 않습니다. **SQL 실행 + 결과 문서 정리**를 자동화하는 보조 도구입니다.
- 방법 A 만으로도 과제는 완성됩니다. (결과 문서는 터미널 출력을 직접 저장해야 함)

#### `sqlite3 student_mgmt.db < sql/01_schema.sql` 읽는 법

이 줄은 **SQL 문이 아니라 터미널(쉘)에 입력하는 명령**입니다. 파이썬과도 관계없습니다.

```
sqlite3   student_mgmt.db   <   sql/01_schema.sql
   ①           ②            ③          ④
```

| 부분 | 뜻 |
|---|---|
| ① `sqlite3` | SQLite 프로그램을 실행한다 |
| ② `student_mgmt.db` | 이 DB 파일을 대상으로 한다 (없으면 새로 만든다) |
| ③ `<` | 오른쪽 파일의 내용을 입력으로 넣는다 (쉘의 입력 리다이렉션) |
| ④ `sql/01_schema.sql` | 입력으로 넣을 SQL 파일 |

풀어 쓰면 **"`01_schema.sql` 에 적힌 SQL 문들을 읽어서 `student_mgmt.db` 에 실행해 줘"** 입니다. 진짜 SQL 문(`CREATE TABLE ...`)은 파일 안에 있습니다.

| 구분 | 역할 | 예 |
|---|---|---|
| SQL 문 | DB 에게 시키는 언어 | `SELECT * FROM student;` |
| `sqlite3` 명령 | SQL 을 실행하는 프로그램을 부르는 쉘 명령 | `sqlite3 student_mgmt.db < 파일` |
| SQLite 전용 명령 | `sqlite3` 대화창 안에서 쓰는 점(`.`) 명령. SQL 이 아님 | `.tables`, `.headers on`, `.quit` |
| 파이썬 스크립트 | SQL 파일 실행 + 결과 문서 정리를 자동화 | `./scripts/run_all.sh` |

### 동료에게 설명할 한 줄
> "SQLite 는 서버 없이 파일 하나로 동작하는 DB 라서, Mac 에 이미 들어 있어 설치 없이 바로 실습할 수 있었습니다. 공용 PC 라서 설치 권한이 없었던 점에서도 알맞았습니다."

---

## 7장. JPA/ORM 으로 이어지는 학습, 이번 미션에서 제외된 범위

### 질문
왜 지금 SQL 부터 배우는가? 미션에서 하지 않은 것은 무엇인가?

### 핵심 정리

#### JPA / ORM 이란?
- **ORM (Object-Relational Mapping)** : 프로그램의 **객체**와 DB 의 **표(행)** 를 서로 이어 주는 기술. 개발자가 SQL 을 직접 안 써도 ORM 이 SQL 을 대신 만들어 준다.
- **JPA** : 자바에서 ORM 을 쓰는 표준 규격.

```
(프로그램)  Student 객체  ◀── ORM 이 변환 ──▶  student 표의 행 (DB)
                         ORM 이 내부에서 SQL 을 만들어 실행
```

#### 왜 지금 SQL 부터인가
- ORM 이 해 주는 일은 결국 **SQL(테이블, 키, 관계, JOIN)** 이다.
- 미션 안내 : 이후 JPA/ORM 학습에 필요한 **관계(1:N), 키(PK/FK), 무결성, 조인 기반 조회 사고방식**을 먼저 익히는 것이 목적이다.
- ORM 이 만든 쿼리가 느리거나 이상할 때 **원인을 SQL 관점에서 이해**할 수 있다.
- 우리 DB 와의 연결 : `student` 1 : N `enrollment` 같은 관계가 나중에 ORM 에서 "학생 객체가 수강 목록을 가진다"로 표현된다.

#### 이번 미션에서 사용하지 않은 것 (제약 사항)

| 항목 | 한 줄 설명 | 이번 미션에서 |
|---|---|---|
| 백엔드 프레임워크 (Spring/Django/Express) | API 나 화면을 만드는 도구 | 사용 금지 : SQL 만 사용 |
| 뷰 (View) | 자주 쓰는 조회 쿼리에 이름을 붙여 **가상의 표**처럼 쓰는 것 | 사용하지 않음 |
| 프로시저 (Stored Procedure) | DB 안에 저장해 두고 호출하는 **SQL 작업 묶음** | 사용하지 않음 (SQLite 는 저장 프로시저를 지원하지 않음) |
| 트리거 (Trigger) | 데이터가 바뀔 때 **자동으로 실행**되는 SQL | 사용하지 않음 |
| 정규화 이론 | 중복을 줄이려고 표를 나누는 **규칙 체계** | 깊게 다루지 않음 : "관계가 자연스럽고 쿼리가 잘 나오는 구조"를 목표로 함 |

> 정규화는 깊게 다루지 않았지만, 학생·강사·과목 정보를 따로 표로 나눠 중복을 줄인 것은 정규화의 기본 생각과 같은 방향입니다. (5장의 "엑셀과 DB 의 차이" 참고)

### 우리 프로젝트와의 연결
- 이번 미션 결과물은 **SQL 만으로 된 DB**이고, 이후 ORM 학습에서 같은 구조(관계, 키)를 객체로 옮긴다.

### 동료에게 설명할 한 줄
> "ORM 도 결국 SQL 을 만들어 주는 도구라서, 먼저 테이블 설계·키·관계·JOIN 을 SQL 로 직접 익혔습니다. 뷰, 프로시저, 트리거, 깊은 정규화는 미션 범위가 아니어서 쓰지 않았습니다."

---

## 8장. 데이터 타입 선택 이유

스키마 [01_schema.sql](../sql/01_schema.sql)의 6개 테이블, 전체 25개 컬럼을 기준으로 정리했다. 식별자는 INTEGER, 문자열 정보는 TEXT, 날짜 의미를 가진 필드는 DATE로 선언했다. 다음 표는 선언과 선택 이유를 함께 보여 준다.

| 테이블 | 컬럼 | 선언 타입 | 선택 이유 및 규칙 |
|---|---|---|---|
| student | id | INTEGER | 학생 식별용 정수 PK. 이름과 독립적으로 연결할 수 있다. |
| student | name | TEXT | 한글 등 문자열 이름을 보존한다. NOT NULL. |
| student | email | TEXT | `@`, `.`, 영문 등을 포함하는 주소. NOT NULL, UNIQUE. |
| student | school | TEXT | 학교명의 문자열을 보존한다. NOT NULL. |
| student | school_level | TEXT | 중등/고등이라는 분류 자체를 읽을 수 있다. NOT NULL, CHECK. |
| student | grade | INTEGER | 정수 학년, 범위 비교가 가능하다. NOT NULL, CHECK(1~3). |
| student | joined_at | DATE | 등록일의 의미를 표현하고 날짜 범위 조회에 활용한다. NOT NULL. |
| teacher | id | INTEGER | 강사 식별용 정수 PK. course가 참조한다. |
| teacher | name | TEXT | 강사 이름을 문자열로 보존한다. NOT NULL. |
| teacher | phone | TEXT | `010`의 앞자리 0과 하이픈을 보존한다. UNIQUE, NULL 허용. |
| subject | id | INTEGER | 과목 식별용 정수 PK. course가 참조한다. |
| subject | name | TEXT | 한글 과목명을 보존한다. NOT NULL, UNIQUE. |
| course | id | INTEGER | 수업 식별용 정수 PK. enrollment가 참조한다. |
| course | course_name | TEXT | 수업명에 한글·숫자·공백이 함께 들어간다. NOT NULL. |
| course | subject_id | INTEGER | subject.id와 같은 정수 키를 사용하는 FK. NOT NULL. |
| course | teacher_id | INTEGER | teacher.id와 같은 정수 키를 사용하는 FK. NOT NULL. |
| course | weekday | TEXT | 월~토의 한글 요일을 그대로 보존한다. NOT NULL, CHECK. |
| enrollment | id | INTEGER | 수강 식별용 정수 PK. score가 참조한다. |
| enrollment | student_id | INTEGER | student.id와 같은 타입으로 연결한다. NOT NULL, FK. |
| enrollment | course_id | INTEGER | course.id와 같은 타입으로 연결한다. NOT NULL, FK. student_id와 복합 UNIQUE. |
| enrollment | enrolled_at | DATE | 수강 등록일을 표현한다. NOT NULL. |
| score | id | INTEGER | 시험 점수 기록 식별용 정수 PK. |
| score | enrollment_id | INTEGER | enrollment.id와 같은 키로 수강 기록과 연결한다. NOT NULL, FK. |
| score | exam_date | DATE | 시험일 표현 및 Q04의 날짜 범위, 최신순 조회에 활용한다. NOT NULL. |
| score | point | INTEGER | 정수 점수의 비교·SUM·AVG를 위한 수치 타입. NOT NULL, CHECK(0~100). |

SQLite에서 타입 선언은 일반 테이블의 값에 타입 친화성(affinity)을 부여한다. `INTEGER PRIMARY KEY`는 rowid 별칭으로 정수 키를 식별하며, 값을 생략하면 자동으로 선택된다. `AUTOINCREMENT`를 선언한 경우와 키 재사용 규칙은 다르다. INTEGER 친화성과 CHECK 범위만으로 소수점 입력까지 차단된다는 보장은 없다.

`DATE`는 날짜라는 설계 의미를 담는 선언 타입이다. SQLite의 실제 저장 클래스는 NULL, INTEGER, REAL, TEXT, BLOB이며 독립적인 날짜 저장 클래스가 없다. DATE 선언의 친화성은 NUMERIC이고, 현재 입력한 YYYY-MM-DD 값은 숫자로 변환되지 않아 TEXT로 저장된다. 고정 길이 ISO 형식이므로 날짜 순서와 문자열 정렬 순서가 일치한다. DATE 선언이나 NOT NULL만으로 유효한 달력 날짜를 강제하지는 않는다.

실제 재실행에서 `typeof(joined_at)`, `typeof(enrolled_at)`, `typeof(exam_date)`를 그룹화해 확인한 결과 각각 15건, 26건, 30건 모두 `text`였다. Q04의 날짜 문자열 비교 결과도 [10행](../results/screenshots/Q04.png)으로 확인했다. [날짜 타입 실험 화면](../results/screenshots/00-date-types.png) · [SQLite 공식 타입 문서](https://sqlite.org/datatype3.html)

## 9장. 복잡한 쿼리 단계별 해설

아래는 초기 샘플 데이터를 메모리 DB에서 재실행하고 확인한 값이다. 기존 [17개 쿼리](../sql/03_queries.sql)를 그대로 사용했다.

### Q11 GROUP BY AVG HAVING

1. `student → enrollment → score`를 INNER JOIN으로 연결한다. 수강 및 시험 점수가 있는 학생의 시험 기록 30건이 연결된다.
2. `GROUP BY s.id, s.name`으로 같은 학생의 기록을 묶는다. 학생 14개 그룹이며 수강이 없는 문태양은 제외된다. 동명이인은 PK가 다르면 별도 그룹이다.
3. 각 그룹에서 `COUNT(sc.id)`로 응시 건수, `AVG(sc.point)`로 평균을 계산한다. 예를 들어 이서연은 95, 81, 98점 총 274점, 평균 91.333…이고 임건우는 159/2 = 79.5점이다.
4. `HAVING AVG(sc.point) >= 80`으로 그룹의 원래 평균을 거른다. 임건우는 탈락하고 6개 그룹이 남는다. WHERE는 개별 행에 대한 조건에 쓰고 HAVING은 집계 결과에 대한 조건에 쓴다.
5. `ROUND(AVG(sc.point), 1)`로 소수점 한 자리 표시값을 계산하고 `ORDER BY avg_point DESC`로 정렬한다. 이서연 91.3, 오서현 90.3, 홍지민 89.0, 장예린 88.5, 김민준 83.7, 정도윤 80.3점 순이다.

```sql
SELECT s.name, COUNT(sc.id) AS exam_count, SUM(sc.point) AS total,
       AVG(sc.point) AS avg_point
FROM student s JOIN enrollment e ON e.student_id = s.id
JOIN score sc ON sc.enrollment_id = e.id
GROUP BY s.id, s.name
ORDER BY avg_point DESC;
```

위 확인 SQL로 HAVING 적용 전 14개 그룹의 건수/총점/평균을 볼 수 있다. [중간 집계 화면](../results/screenshots/Q11-steps.png) · [원본 Q11 결과](../results/screenshots/Q11.png) · [가이드 7장 그룹 집계](https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/07-group-aggregation.md)

### Q14 서브쿼리

원본 Q14는 전체 시험 평균을 기준으로 점수가 더 높은 시험 기록 중 상위 10건을 구한다. 학생별 평균이 아닌 시험 기록별 비교이므로 같은 학생이 여러 번 나올 수 있다.

| 논리적 이해 순서 | 확인할 SQL 또는 원본 구문 | 실제 초기 데이터 결과 |
|---|---|---|
| 1. 전체 시험 기록 확인 | `SELECT COUNT(*) FROM score;` | 30건 |
| 2. 총점 및 평균 계산 | `SELECT SUM(point), AVG(point) FROM score;` | 2,400점 / 80.0점 |
| 3. 전체 평균을 초과하는 기록 확인 | `SELECT COUNT(*) FROM score WHERE point > (SELECT AVG(point) FROM score);` | 16건 (80점은 제외) |
| 4. 학생·수강·수업 정보 연결 | `score sc JOIN enrollment e ON e.id = sc.enrollment_id JOIN student s ON s.id = e.student_id JOIN course c ON c.id = e.course_id`와 동일 조건 | 16건 유지, 학생·수업 명칭 조회 가능 |
| 5. 내림차순 정렬 | `ORDER BY sc.point DESC` | 가장 높은 점수 98점부터 정렬 |
| 6. 상위 10건 출력 | `LIMIT 10` | 98, 97, 95, 94, 93, 92, 91, 90, 89, 88점 |

```sql
SELECT COUNT(*) AS exams, SUM(point) AS total, AVG(point) AS average FROM score;
SELECT COUNT(*) AS above_average FROM score WHERE point > (SELECT AVG(point) FROM score);
SELECT COUNT(*) AS joined_rows
FROM score sc JOIN enrollment e ON e.id = sc.enrollment_id
JOIN student s ON s.id = e.student_id JOIN course c ON c.id = e.course_id
WHERE sc.point > (SELECT AVG(point) FROM score);
```

위 단계는 학습자가 결과를 이해하기 위한 논리적 풀이 순서이다. 실제 SQLite 옵티마이저는 조인 순서, 인덱스 선택, 스캔 등을 결정한다. `EXPLAIN QUERY PLAN`은 이 물리적 접근 계획을 보여 준다. 단계별 확인 SQL의 실행 순서가 엔진의 Q14 물리적 실행 순서라는 의미는 없다. [Q14 중간 검증](../results/screenshots/Q14-steps.png) · [Q14 최종 결과](../results/screenshots/Q14.png) · [가이드 8장 서브쿼리와 인덱스](https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/chapters/08-subquery-index.md)

### Q15 인덱스 생성 전후

초기 메모리 DB에서 `PRAGMA index_list('enrollment')`와 `PRAGMA index_info('sqlite_autoindex_enrollment_1')`로 복합 UNIQUE 자동 인덱스를 확인했다.

| 시점 | `EXPLAIN QUERY PLAN SELECT * FROM enrollment WHERE student_id = 5`의 detail |
|---|---|
| 생성 전 | `SEARCH enrollment USING INDEX sqlite_autoindex_enrollment_1 (student_id=?)` |
| Q15 실행 후 | `SEARCH enrollment USING INDEX idx_enrollment_student_id (student_id=?)` |

복합 UNIQUE `(student_id, course_id)` 자동 인덱스의 첫 열이 student_id이므로 해당 검색에서 이미 탐색 가능한 구조이다. Q15가 추가한 단일 인덱스도 탐색에 사용됐다. 학생 5번의 수강 기록은 2건이다. 인덱스는 WHERE 또는 JOIN의 특정 키 탐색에 유리하지만 저장 공간과 INSERT/UPDATE/DELETE 시 유지 비용이 생긴다. 이 단일 인덱스는 자동 복합 인덱스와 사용 목적이 겹칠 수 있다. 계획을 확인했으며 처리 시간 차이는 측정하지 않았다. 기존 자동 생성 결과의 `notused` 값(0)과 이번 SQLite 3.50.4의 값(62)은 버전 차이에 영향을 받으므로 detail 중심으로 읽는다. [생성 전 화면](../results/screenshots/Q15-before.png) · [Q15 화면](../results/screenshots/Q15.png) · [생성 후 인덱스 목록](../results/screenshots/Q15-after.png) · [SQLite 공식 Query Planning](https://sqlite.org/queryplanner.html)

## 10장. 학습 및 문제 해결 기록

기존 학습 노트 4~6장의 질문과 이번 재현 실험을 근거로 정리했다. 아래 기록은 확인한 동작과 학습 내용을 다룬다.

### 사례 1. 외래키 검사는 연결마다 어떻게 설정되는가

- 문제 또는 의문 → FK 선언이 있어도 새 연결에서 검사하는가?
- 원인 → SQLite의 FK 검사 설정은 연결 단위이며 초기 설정은 환경에 따라 확인해야 한다.
- 해결 또는 확인 방법 → `PRAGMA foreign_keys;`로 각 연결을 확인하고 트랜잭션 시작 전 `PRAGMA foreign_keys = ON;`을 실행한다. 별도 메모리 연결에서 OFF → 잘못된 수강 INSERT → `foreign_key_check` → ROLLBACK → ON을 비교했다.
- 실행 결과 → 테스트 연결 기본값 0, OFF에서 잘못된 입력 1행 허용 및 위반 1행 검출. 롤백 후 위반 0행, 원래 연결은 1 유지. [실행 화면](../results/screenshots/02-fk-connection.png)
- 배운 점 → FK 선언과 활성화 설정을 함께 확인하고 매 연결에서 명시적으로 켠다. [SQLite 외래키 공식 문서](https://sqlite.org/foreignkeys.html)

### 사례 2. FK 위반 및 잘못된 데이터 입력 차단

- 문제 또는 의문 → 없는 학생 999의 수강 신청이나 수강 중인 학생 1의 삭제가 가능한가?
- 원인 → 자식 행이 존재하지 않는 부모를 참조하게 되어 참조 무결성을 위반한다.
- 해결 또는 확인 방법 → FK ON 상태에서 두 SQL을 실행하고 SAVEPOINT로 각각 되돌린다. 중복 PK, NULL, 중복 수강, 150점 입력도 각각 시도한다.
- 실행 결과 → 두 FK 실험 모두 `FOREIGN KEY constraint failed`, 나머지는 UNIQUE, NOT NULL, CHECK 오류로 차단. 실험 후 `PRAGMA foreign_key_check` 0행. [실행 화면](../results/screenshots/01-integrity.png)
- 배운 점 → 데이터 규칙을 DB가 검사하고, 부모 → 자식 순으로 입력하며 참조 관계를 검토하고 삭제한다.

### 사례 3. INNER JOIN과 LEFT JOIN 결과 차이

- 문제 또는 의문 → 전체 학생 15명을 조회하려 했을 때 수강이 없는 학생은 어떻게 보이는가?
- 원인 → INNER JOIN은 연결 조건을 만족하는 행만 남기고 LEFT JOIN은 왼쪽의 불일치 행도 NULL과 함께 남긴다.
- 해결 또는 확인 방법 → 두 JOIN의 `COUNT(*)`, `COUNT(DISTINCT s.id)`와 student.id=15의 LEFT JOIN 결과를 비교한다.
- 실행 결과 → INNER 26행/14명, LEFT 27행/15명, 문태양의 수강 ID NULL. Q08은 NULL 조건으로 문태양 1명을 찾는다. [JOIN 비교](../results/screenshots/03-join-comparison.png) · [Q08](../results/screenshots/Q08.png)
- 배운 점 → 결과의 포함 범위와 행 수를 ERD의 관계 및 쿼리 목적과 비교해야 한다.

### 사례 4. UPDATE/DELETE 순서와 안전한 재실행

- 문제 또는 의문 → 수정·삭제 후에도 처음과 같은 조회·평균 결과를 재현할 수 있는가?
- 원인 → Q16은 점수 값을 바꾸고 Q17은 학생 행을 지우므로 다음 실행의 초기 데이터가 달라진다.
- 해결 또는 확인 방법 → 조회·집계와 Q15를 먼저 확인하고, Q16·Q17은 마지막에 수행한다. WHERE로 대상을 제한하고 변경 전후와 영향 행 수를 확인한다. 재실행은 새 `:memory:` 연결에서 schema → sample → queries 순서로 진행한다.
- 실행 결과 → Q16 점수 58 → 62, 영향 1행. Q17 학생 수 15 → 14, 영향 1행. 변경 후 FK 위반 0행, 새 연결에서는 다시 58점·학생 15명으로 시작한다. [Q16](../results/screenshots/Q16.png) · [Q17](../results/screenshots/Q17.png) · [새 연결 및 최종 FK 확인](../results/screenshots/04-final-state.png)
- 배운 점 → 변경되는 상태를 고려해 실습 순서와 초기화 방법을 설계하고 기존 사용 DB와 격리한다.

---

## 부록. 참고 자료

- 저장소 README 와 `results/query_results.md`
- [SQLite 공식 사이트 : Most Widely Deployed](https://sqlite.org/famous.html)
- [B6-1 학습 가이드(instructor notes)](https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-guides/main-m11/instructor-notes.md)
- [B6-1 미션 스토리](https://github.com/hyun02063185-AX-beginner/codyssey-mission-tech-glossary/blob/main/content/mission-stories/main-m11/storyboard-v0.2.md)
- [시연 안내서](peer-review.md) · [실제 실행 증빙](../results/evidence.md)
