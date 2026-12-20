# B6-1 동료평가 시연 안내서

학생 · 수업 · 수강 · 성적을 나누어 저장하고, 키로 연결해 필요한 답을 찾는 과정을 확인한다. [B4-1 시연 안내서][b4]의 준비 → 시연 → 결과 확인 방식을 따른다.

**12분 시연** · STEP 0~2 (3분), STEP 3~4 (3분), STEP 5~7 (4분), STEP 8 및 정리 (2분). 대표 쿼리를 실행하고 나머지는 [전체 17개 실행 증빙](../results/evidence.md)에서 확인한다.

교육장 Mac을 초기화한 뒤에는 [README Quick Start](../README.md#0-quick-start--환경-준비-및-시연-시작)로 저장소를 복제하고 준비 스크립트를 실행한다. 각 STEP의 학습 자료는 배포된 미션 스토리의 관련 화면과 학습 가이드의 해당 장으로 열린다. 원고와 그림은 [참고 자료](#원고-및-그림-참고-자료)에 연결했다.

## STEP 0. SQLite 환경 및 DB 준비 (1분)

**무엇을 확인하는가** · SQLite 버전, 새 실습 DB와 외래키 검사 설정.

**시연** · 교육장 Mac 터미널의 저장소 루트에서 먼저 환경을 점검한다. Quick Start에서 이미 `[DONE]`을 확인했다면 준비 스크립트를 건너뛰고 시연 명령을 실행한다.

```bash
bash scripts/prepare-demo.sh
python3 -B -i scripts/peer_review.py
```

준비 스크립트는 별도 메모리 DB에서 로딩 및 Q01~Q17 사전 검증을 마치고 종료한다. 시연 명령은 새로운 연결을 시작한다. 이후 모든 STEP의 `>>>` 프롬프트에 아래 Python 코드 블록을 입력한다. `show()`는 실제 SQL과 결과를 출력하고, `q()`는 [03_queries.sql](../sql/03_queries.sql)의 지정된 원본 쿼리를 실행한다. Python 3를 사용할 수 없는 경우 [SQLite CLI 대체 시연](#sqlite-cli-대체-시연)을 이용한다.

```python
show("SELECT sqlite_version();")
show("PRAGMA foreign_keys;")
```

**확인** · SQLite 버전(증빙 환경 3.50.4), `foreign_keys = 1`.

**설명** · 스크립트는 `:memory:` 연결을 생성하고 FK 검사를 켠 뒤 [01_schema.sql](../sql/01_schema.sql) → [02_sample_data.sql](../sql/02_sample_data.sql) 순서로 실행한다. 이후 같은 연결에서 Q01~Q17 중 대표 쿼리를 순서대로 실행한다. 실습 종료 시 메모리 DB가 사라진다. 기존 DB 파일에는 접속하지 않는다. `01_schema.sql`에는 DROP TABLE이 있어 사용 중인 DB에서 실행하면 안 된다.

**학습 자료** · [미션 스토리 S04-1 · SQL과 DBMS][s04-1] · [가이드 1장 DB 기초][g1] · [학습 노트 6장](mission_study.md#6장-내-pc-에-sqlite-가-기본으로-있는-이유) · [DBMS/SQLite 그림][v1]

## STEP 1. 테이블 설계 및 ERD (1분)

**무엇을 확인하는가** · ERD의 6개 테이블과 1:N 관계 5개가 실제 선언과 일치하는지 확인.

![기존 B6-1 ERD](images/erd.png)

**시연**

```python
overview()
date_types()
```

**확인** · `student`, `teacher`, `subject`, `course`, `enrollment`, `score` 6개와 FK 목록 5개. 세 날짜 컬럼의 모든 값은 TEXT 저장 클래스. [실행 화면](../results/screenshots/00-setup.png) · [날짜 타입](../results/screenshots/00-date-types.png)

**설명** · 상자는 테이블, 선은 관계이다. 수업은 과목·강사를 각각 참조하고, 수강은 학생·수업을 참조하며, 점수는 수강을 참조한다. 학생과 수업의 N:M을 `enrollment`로 연결한다. 정수 ID가 키이고 이름·전화번호는 TEXT, 날짜는 DATE로 선언한 YYYY-MM-DD 문자열이다. [전체 컬럼 타입 선택 이유](mission_study.md#8장-데이터-타입-선택-이유)

**학습 자료** · [미션 스토리 S01-1 · ERD 설계도][s01-1] · [S02-3 · 키와 관계][s02-3] · [가이드 2장 모델링][g2] · [가이드 3장 키와 관계][g3] · [6개 테이블 ERD 그림][v2] · [N:M 연결 테이블 그림][v3]

## STEP 2. 샘플 데이터 입력 및 행 수 확인 (1분)

**무엇을 확인하는가** · 부모부터 자식 순서로 샘플 데이터 입력이 완료됐는지 확인.

**시연** · 앞 STEP `overview()`의 마지막 COUNT 결과를 확인하거나 다음을 실행한다.

```python
show("SELECT COUNT(*) FROM student;")
show("SELECT COUNT(*) FROM score;")
```

**확인** · 학생 15, 강사 10, 과목 10, 수업 12, 수강 26, 점수 30행. [전체 행 수 화면](../results/screenshots/00-setup.png)

**설명** · 학생·강사·과목을 먼저 넣고 수업 → 수강 → 점수 순서로 입력해야 FK가 가리킬 부모가 존재한다. 문태양(id=15)은 수강이 없고 영어 회화(id=12)는 수강생이 없어 LEFT JOIN 실습에 쓰인다.

**학습 자료** · [미션 스토리 S02-2 · 주제별 표로 나누기][s02-2] · [가이드 3장 키와 관계][g3] · [가이드 4장 무결성][g4] · [샘플 SQL](../sql/02_sample_data.sql)

## STEP 3. PK/FK 및 제약조건 검증 (1.5분)

**무엇을 확인하는가** · 데이터의 무결성을 DB가 보장하는지 확인.

**시연**

```python
integrity()
fk_connection()
```

**확인** · 없는 학생 999 수강 입력과 수강 있는 학생 1 삭제는 `FOREIGN KEY constraint failed`. 중복 PK, NULL 필수값, 중복 수강, 150점도 각각 제약으로 차단된다. `foreign_key_check`는 0행. 별도 메모리 연결에서는 FK가 0일 때 잘못된 입력 1행이 가능하며 롤백 후 위반 0행, 원래 연결은 1을 유지한다. [제약조건 화면](../results/screenshots/01-integrity.png) · [연결별 FK 화면](../results/screenshots/02-fk-connection.png)

**설명** · PK는 행을 식별하고, FK는 부모 데이터의 존재를 확인한다. UNIQUE는 중복, NOT NULL은 누락, CHECK는 값 범위를 제한한다. SQLite의 FK 설정은 연결별로 확인해야 한다. 실험은 SAVEPOINT/ROLLBACK 또는 별도 메모리 연결에서 한다.

**학습 자료** · [미션 스토리 S02-3 · PK와 FK][s02-3] · [가이드 4장 무결성][g4] · [FK 검사 스위치 그림][v4] · [학습 노트 5장](mission_study.md#5장-pk--fk-와-무결성-엑셀과-db-의-차이)

## STEP 4. 기본 조회 및 JOIN (1.5분)

**무엇을 확인하는가** · 조건 조회와 테이블 연결, 연결된 행이 없는 경우의 차이.

**시연**

```python
q("Q01")
q("Q05")
q("Q08")
join_comparison()
```

**확인** · Q01 중등 2학년 3명, Q05 수강 목록 26행, Q08 문태양 1행. INNER JOIN은 26행/학생 14명, LEFT JOIN은 27행/학생 15명(문태양의 수강 ID는 NULL). [Q01](../results/screenshots/Q01.png) · [Q05](../results/screenshots/Q05.png) · [Q08](../results/screenshots/Q08.png) · [JOIN 비교](../results/screenshots/03-join-comparison.png)

**설명** · WHERE로 조건을 고르고 ORDER BY로 정렬한다. JOIN은 ON의 키 값으로 연결한다. INNER는 짝이 있는 행, LEFT는 왼쪽 표의 짝 없는 행까지 남긴다. LEFT JOIN 후 `e.id IS NULL`은 수강이 없는 학생을 찾는 조건이다.

**학습 자료** · [미션 스토리 S03-1 · SQL로 조회하기][s03-1] · [S03-2 · JOIN][s03-2] · [S03-3 · INNER와 LEFT][s03-3] · [가이드 5장 SQL][g5] · [가이드 6장 JOIN][g6] · [JOIN 비교 그림][v6]

## STEP 5. GROUP BY 및 집계 (1분)

**무엇을 확인하는가** · 수업별 인원과 학생별 평균, 집계 조건.

**시연**

```python
q("Q10")
q11_steps()
q("Q11")
```

**확인** · Q10은 12개 수업과 영어 회화 0명, Q11은 14명 중 평균 80점 이상 6명(이서연 91.3점 등). [Q10](../results/screenshots/Q10.png) · [Q11 중간 집계](../results/screenshots/Q11-steps.png) · [Q11](../results/screenshots/Q11.png)

**설명** · GROUP BY로 같은 학생 ID를 묶고 AVG, COUNT를 계산한 뒤 HAVING으로 그룹을 거른다. `COUNT(e.id)`는 NULL을 제외해서 수강생 0명이 나온다. [Q11 단계별 해설](mission_study.md#q11-group-by-avg-having)

**학습 자료** · [미션 스토리 S04-1 · SQL의 집계 역할][s04-1] · [가이드 7장 집계][g7] · [그룹 집계 그림][v7]

## STEP 6. 서브쿼리 (1.5분)

**무엇을 확인하는가** · 전체 평균보다 높은 시험 기록을 어떻게 찾는지 확인.

**시연**

```python
q14_steps()
q("Q14")
```

**확인** · 점수 30건, 총점 2,400, 평균 80, 평균 초과 16건, JOIN 후 16건. 최종 내림차순 상위 10건(98~88점). [중간 결과](../results/screenshots/Q14-steps.png) · [Q14](../results/screenshots/Q14.png)

**설명** · 서브쿼리 평균은 전체 시험 기록에 대한 하나의 값이다. 각 점수를 비교한 뒤 학생·수강·수업을 연결하고 정렬·LIMIT한다. 논리적 풀이 순서는 옵티마이저의 실제 실행 계획과 구분한다. [Q14 단계별 해설](mission_study.md#q14-서브쿼리)

**학습 자료** · [미션 스토리 S04-1 · SQL 요청과 실행][s04-1] · [가이드 8장 서브쿼리·인덱스][g8] · [서브쿼리 그림][v8s]

## STEP 7. 인덱스 및 실행 계획 (1.5분)

**무엇을 확인하는가** · 같은 조건 조회에서 명시적 인덱스 생성 전후 계획과 중복 가능성.

**시연** · 새 연결의 첫 Q15 실행 전에 `index_before()`를 호출한다.

```python
index_before()
q("Q15")
index_after()
```

**확인** · 생성 전 `SEARCH ... USING INDEX sqlite_autoindex_enrollment_1 (student_id=?)`, 생성 후 `SEARCH ... USING INDEX idx_enrollment_student_id (student_id=?)`. 학생 5번 수강 2건. [생성 전](../results/screenshots/Q15-before.png) · [Q15 생성 후 계획](../results/screenshots/Q15.png) · [인덱스 목록](../results/screenshots/Q15-after.png)

**설명** · `UNIQUE(student_id, course_id)`의 자동 복합 인덱스 첫 열로도 탐색 가능하다. 명시적 인덱스가 선택되었으나, 작은 데이터에서 성능 향상 수치는 측정하지 않았다. 조회에 유리한 인덱스는 공간과 갱신 비용을 쓰므로 실제 쿼리와 계획으로 중복 여부를 판단한다.

**학습 자료** · [미션 스토리 S04-2 · 구조를 이해하고 결과 검증하기][s04-2] · [가이드 8장 서브쿼리·인덱스][g8] · [인덱스 그림][v8i]

## STEP 8. UPDATE 및 DELETE (2분)

**무엇을 확인하는가** · 변경 대상 조건과 변경 전후/영향 행 수, FK를 지키는 삭제.

**시연** · 조회·집계·인덱스 확인을 마친 뒤 실행한다.

```python
q("Q16")
q("Q17")
final_state()
exit()
```

**확인** · 점수 id=7은 58 → 62, 영향 1행. 학생 수 15 → 14, 영향 1행. FK 위반 0행, 별도 새 연결의 점수 58점과 학생 15명. [Q16](../results/screenshots/Q16.png) · [Q17](../results/screenshots/Q17.png) · [재실행 검증](../results/screenshots/04-final-state.png)

**설명** · WHERE로 수정 대상을 제한하고 변경 전후 SELECT와 영향 행을 확인한다. Q17은 수강 기록이 없는 학생 15만 삭제한다. Q16~Q17은 상태를 바꾸므로 다시 시연할 때는 STEP 0부터 새 메모리 DB로 시작한다. 조회 결과도 초기 데이터 기준으로 재현된다.

**학습 자료** · [미션 스토리 S04-1 · SQL의 수정 역할][s04-1] · [가이드 9장 수정·삭제][g9] · [수정·삭제 그림][v9] · [학습 및 문제 해결 기록](mission_study.md#10장-학습-및-문제-해결-기록)

전체 실행은 `python3 -B scripts/peer_review.py --all`로 확인할 수 있다. [AI 평가 보완 근거 위치](../results/evidence.md#ai-평가-보완-근거)

## SQLite CLI 대체 시연

Python 3 또는 내장 `sqlite3` 모듈을 사용할 수 없지만 Mac 기본 `sqlite3` 명령은 실행할 수 있다면, 같은 원본 SQL을 한 메모리 연결에서 직접 실행한다. 먼저 Mac 터미널의 저장소 루트에서 시작한다.

```bash
sqlite3 -version
sqlite3 -init /dev/null :memory:
```

`sqlite>` 프롬프트에 아래 블록을 순서대로 입력한다. `-init /dev/null`로 사용자 초기화 스크립트 실행을 건너뛰고, `:memory:`에만 접속한다. 기존 DB 파일을 열지 않는다.

**STEP 0~2 · 준비 및 초기 데이터 검증**

```sql
.bail on
.headers on
.mode column
.nullvalue NULL
.echo on
.read sql/01_schema.sql
.read sql/02_sample_data.sql
PRAGMA foreign_keys;
.tables
SELECT m.name AS child, f.[from] AS fk, f.[table] AS parent, f.[to] AS pk
FROM sqlite_schema m, pragma_foreign_key_list(m.name) f
WHERE m.type='table' ORDER BY m.name, f.id;
SELECT 'student' AS table_name, COUNT(*) AS row_count FROM student
UNION ALL SELECT 'teacher', COUNT(*) FROM teacher
UNION ALL SELECT 'subject', COUNT(*) FROM subject
UNION ALL SELECT 'course', COUNT(*) FROM course
UNION ALL SELECT 'enrollment', COUNT(*) FROM enrollment
UNION ALL SELECT 'score', COUNT(*) FROM score;
PRAGMA foreign_key_check;
```

FK 1, 테이블 6개, FK 선언 5개, 행 수 15/10/10/12/26/30, 위반 0건을 확인한다.

**STEP 3 · FK 위반 차단과 안전한 복구**

```sql
.bail off
SAVEPOINT integrity_test;
INSERT INTO enrollment(student_id, course_id, enrolled_at)
VALUES (999, 1, '2026-10-01');
DELETE FROM student WHERE id = 1;
ROLLBACK TO integrity_test;
RELEASE integrity_test;
.bail on
PRAGMA foreign_key_check;
```

두 SQL 모두 FK 제약조건 오류가 발생해야 한다. 예상 오류 뒤에도 실행을 이어가기 위해 `.bail off`를 사용하고 실험 종료 후 다시 켠다. `foreign_key_check` 결과는 0행이다.

**STEP 4~8 · 원본 쿼리 전체 실행**

```sql
SELECT COUNT(*) AS exams, SUM(point) AS total, AVG(point) AS average FROM score;
SELECT COUNT(*) AS above_average FROM score WHERE point > (SELECT AVG(point) FROM score);
PRAGMA index_list('enrollment');
EXPLAIN QUERY PLAN SELECT * FROM enrollment WHERE student_id = 5;
.changes on
.read sql/03_queries.sql
.changes off
PRAGMA foreign_key_check;
.quit
```

Q14의 중간값(30건·2,400점·80점·16건)과 Q15 생성 전 자동 인덱스를 먼저 확인한다. `.read`는 Q01~Q17을 원래 순서대로 실행하고 Q15 생성 후 계획과 Q16·Q17 전후 조회를 표시한다. 수정 또는 삭제 직후 `changes: 1`을 확인한다. 마지막 FK 위반은 0행이어야 한다. 대표 쿼리의 설명은 위 STEP 4~8을 참고한다. 다시 실행하려면 `.quit` 후 새 `:memory:` 연결에서 처음부터 시작한다. CLI 명령 동작은 [SQLite 공식 CLI 문서](https://www.sqlite.org/cli.html)를 참고한다.

## 준비 환경 및 링크 검증 기록

- 준비 스크립트는 Windows의 Git Bash 5.3.9 및 Python 3.14.6/SQLite 3.50.4에서 문법 검사와 2회 연속 실행을 확인했다. 사용자 DB가 있는 격리 복사본의 파일 해시가 모두 유지됐고, Python 3가 없는 환경을 모의하여 `[FAIL]` 및 대체 실행 안내도 확인했다. macOS 기본 Bash 3.2에서 지원되는 구문만 사용했다. 실제 교육장 Intel iMac/macOS에서는 미검증 상태이며, 해당 환경에서 Quick Start의 `[DONE]`과 시연을 확인해야 한다.
- 검증 PC에는 SQLite CLI가 없어 CLI 명령의 직접 실행은 미검증이다. 대체 시연의 SQL 순서는 Python 내장 SQLite의 메모리 DB로 재실행해 예상 FK 오류 2건, 최종 점수 62점, 학생 14명 및 FK 위반 0건을 확인했다.
- GitHub Pages의 관련 스토리 화면 8개와 가이드 1~9장은 브라우저의 실제 렌더링에서 화면 ID와 장 제목을 확인했다. 집계·서브쿼리·인덱스·수정/삭제의 세부 설명은 해당 가이드에서 확인한다.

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
