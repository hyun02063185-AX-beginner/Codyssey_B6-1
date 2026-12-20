# 쿼리 실행 결과

`scripts/run_all.sh` 로 자동 생성된 문서입니다. (DB: SQLite, 새 DB에서 01 -> 02 -> 03 순서로 실행)

## Q01. 중등 2학년 학생 목록

> 확인: WHERE 조건 두 개와 ORDER BY 로 특정 학년 학생을 이름순으로 조회한다.

```sql
SELECT id, name, school, school_level, grade
FROM student
WHERE school_level = '중등' AND grade = 2
ORDER BY name;
```

| id | name | school | school_level | grade |
|---|---|---|---|---|
| 13 | 배현우 | 한빛중 | 중등 | 2 |
| 2 | 이서연 | 한빛중 | 중등 | 2 |
| 4 | 최유나 | 새봄중 | 중등 | 2 |

*(3행)*

![Q01 실제 실행 화면](screenshots/Q01.png)

## Q02. 시험 점수 상위 5건

> 확인: ORDER BY DESC 와 LIMIT 로 가장 높은 점수 5건을 뽑는다.

```sql
SELECT id, enrollment_id, exam_date, point
FROM score
ORDER BY point DESC
LIMIT 5;
```

| id | enrollment_id | exam_date | point |
|---|---|---|---|
| 28 | 3 | 2026-10-03 | 98 |
| 19 | 19 | 2026-09-23 | 97 |
| 3 | 3 | 2026-09-05 | 95 |
| 30 | 13 | 2026-10-09 | 94 |
| 21 | 21 | 2026-10-02 | 93 |

*(5행)*

![Q02 실제 실행 화면](screenshots/Q02.png)

## Q03. 성이 '김'인 학생 검색

> 확인: LIKE 패턴 검색으로 이름 앞부분이 일치하는 학생을 찾는다.

```sql
SELECT id, name, email
FROM student
WHERE name LIKE '김%'
ORDER BY id;
```

| id | name | email |
|---|---|---|
| 1 | 김민준 | minjun.kim@example.com |
| 9 | 김서윤 | seoyun.kim@example.com |

*(2행)*

![Q03 실제 실행 화면](screenshots/Q03.png)

## Q04. 2026-10-01 이후 시험 기록 (최신순)

> 확인: 날짜 범위 조건(WHERE)과 최신순 정렬로 최근 시험 기록을 조회한다.

```sql
SELECT id, enrollment_id, exam_date, point
FROM score
WHERE exam_date >= '2026-10-01'
ORDER BY exam_date DESC, point DESC;
```

| id | enrollment_id | exam_date | point |
|---|---|---|---|
| 30 | 13 | 2026-10-09 | 94 |
| 29 | 9 | 2026-10-08 | 82 |
| 24 | 24 | 2026-10-06 | 84 |
| 26 | 26 | 2026-10-04 | 89 |
| 22 | 22 | 2026-10-04 | 66 |
| 28 | 3 | 2026-10-03 | 98 |
| 27 | 1 | 2026-10-03 | 91 |
| 21 | 21 | 2026-10-02 | 93 |
| 25 | 25 | 2026-10-02 | 77 |
| 23 | 23 | 2026-10-02 | 71 |

*(10행)*

![Q04 실제 실행 화면](screenshots/Q04.png)

## Q05. 학생별 수강 중인 수업 목록

> 확인: INNER JOIN 으로 student - enrollment - course 3개 테이블을 연결한다.

```sql
SELECT s.name AS student_name, c.course_name, c.weekday
FROM student s
INNER JOIN enrollment e ON e.student_id = s.id
INNER JOIN course c     ON c.id = e.course_id
ORDER BY s.id, c.id;
```

| student_name | course_name | weekday |
|---|---|---|
| 김민준 | 중등 수학 기초 | 월 |
| 김민준 | 중등 영어 독해 | 화 |
| 이서연 | 중등 수학 기초 | 월 |
| 이서연 | 중등 과학 탐구 | 수 |
| 박지호 | 중등 영어 독해 | 화 |
| 박지호 | 중등 과학 탐구 | 수 |
| 최유나 | 중등 수학 기초 | 월 |
| 최유나 | 파이썬 코딩 입문 | 금 |
| 정도윤 | 고등 물리 I | 목 |
| 정도윤 | 고등 수학 심화 | 토 |
| 한지우 | 고등 물리 I | 목 |
| 한지우 | 고등 화학 I | 금 |
| 오서현 | 고등 화학 I | 금 |
| 오서현 | 고등 생명과학 I | 월 |
| 윤하준 | 고등 생명과학 I | 월 |
| 윤하준 | 고등 지구과학 I | 화 |
| 김서윤 | 고등 지구과학 I | 화 |
| 김서윤 | 한국사 핵심 정리 | 목 |
| 장예린 | 국어 문법 정리 | 수 |
| 장예린 | 한국사 핵심 정리 | 목 |
| 임건우 | 파이썬 코딩 입문 | 금 |
| 임건우 | 고등 수학 심화 | 토 |
| 송다은 | 중등 영어 독해 | 화 |
| 송다은 | 국어 문법 정리 | 수 |
| 배현우 | 파이썬 코딩 입문 | 금 |
| 홍지민 | 고등 수학 심화 | 토 |

*(26행)*

![Q05 실제 실행 화면](screenshots/Q05.png)

## Q06. 수업별 과목과 담당 강사

> 확인: INNER JOIN 으로 course - subject - teacher 를 연결해 수업 정보를 한 번에 본다.

```sql
SELECT c.course_name, sb.name AS subject_name, t.name AS teacher_name, c.weekday
FROM course c
INNER JOIN subject sb ON sb.id = c.subject_id
INNER JOIN teacher t  ON t.id = c.teacher_id
ORDER BY c.id;
```

| course_name | subject_name | teacher_name | weekday |
|---|---|---|---|
| 중등 수학 기초 | 수학 | 박서준 | 월 |
| 중등 영어 독해 | 영어 | 김하늘 | 화 |
| 중등 과학 탐구 | 통합과학 | 이도현 | 수 |
| 고등 물리 I | 물리 | 최수빈 | 목 |
| 고등 화학 I | 화학 | 정유진 | 금 |
| 고등 생명과학 I | 생명과학 | 강민석 | 월 |
| 고등 지구과학 I | 지구과학 | 조은채 | 화 |
| 국어 문법 정리 | 국어 | 윤지후 | 수 |
| 한국사 핵심 정리 | 한국사 | 장서아 | 목 |
| 파이썬 코딩 입문 | 코딩 | 임태현 | 금 |
| 고등 수학 심화 | 수학 | 박서준 | 토 |
| 영어 회화 | 영어 | 김하늘 | 토 |

*(12행)*

![Q06 실제 실행 화면](screenshots/Q06.png)

## Q07. 학생 이름 + 수업명 + 시험 점수

> 확인: INNER JOIN 4개 테이블(student - enrollment - course - score)로 성적표 형태를 만든다.

```sql
SELECT s.name AS student_name, c.course_name, sc.exam_date, sc.point
FROM score sc
INNER JOIN enrollment e ON e.id = sc.enrollment_id
INNER JOIN student s    ON s.id = e.student_id
INNER JOIN course c     ON c.id = e.course_id
ORDER BY s.id, sc.exam_date
LIMIT 10;
```

| student_name | course_name | exam_date | point |
|---|---|---|---|
| 김민준 | 중등 수학 기초 | 2026-09-05 | 88 |
| 김민준 | 중등 영어 독해 | 2026-09-06 | 72 |
| 김민준 | 중등 수학 기초 | 2026-10-03 | 91 |
| 이서연 | 중등 수학 기초 | 2026-09-05 | 95 |
| 이서연 | 중등 과학 탐구 | 2026-09-13 | 81 |
| 이서연 | 중등 수학 기초 | 2026-10-03 | 98 |
| 박지호 | 중등 영어 독해 | 2026-09-06 | 64 |
| 박지호 | 중등 과학 탐구 | 2026-09-13 | 70 |
| 최유나 | 중등 수학 기초 | 2026-09-05 | 58 |
| 최유나 | 파이썬 코딩 입문 | 2026-09-18 | 90 |

*(10행)*

![Q07 실제 실행 화면](screenshots/Q07.png)

## Q08. 수강 신청이 없는 학생

> 확인: LEFT JOIN 후 NULL 인 행만 골라 연결 데이터가 없는 학생을 찾는다.

```sql
SELECT s.id, s.name, s.school
FROM student s
LEFT JOIN enrollment e ON e.student_id = s.id
WHERE e.id IS NULL;
```

| id | name | school |
|---|---|---|
| 15 | 문태양 | 새봄중 |

*(1행)*

![Q08 실제 실행 화면](screenshots/Q08.png)

## Q09. 수강생이 없는 수업

> 확인: LEFT JOIN 으로 수강 기록이 하나도 없는 수업을 찾는다.

```sql
SELECT c.id, c.course_name, t.name AS teacher_name
FROM course c
LEFT JOIN enrollment e ON e.course_id = c.id
INNER JOIN teacher t   ON t.id = c.teacher_id
WHERE e.id IS NULL;
```

| id | course_name | teacher_name |
|---|---|---|
| 12 | 영어 회화 | 김하늘 |

*(1행)*

![Q09 실제 실행 화면](screenshots/Q09.png)

## Q10. 수업별 수강생 수

> 확인: COUNT 와 GROUP BY 로 수업마다 몇 명이 수강하는지 센다 (수강생 0명 수업 포함).

```sql
SELECT c.course_name, COUNT(e.id) AS student_count
FROM course c
LEFT JOIN enrollment e ON e.course_id = c.id
GROUP BY c.id, c.course_name
ORDER BY student_count DESC, c.id;
```

| course_name | student_count |
|---|---|
| 중등 수학 기초 | 3 |
| 중등 영어 독해 | 3 |
| 파이썬 코딩 입문 | 3 |
| 고등 수학 심화 | 3 |
| 중등 과학 탐구 | 2 |
| 고등 물리 I | 2 |
| 고등 화학 I | 2 |
| 고등 생명과학 I | 2 |
| 고등 지구과학 I | 2 |
| 국어 문법 정리 | 2 |
| 한국사 핵심 정리 | 2 |
| 영어 회화 | 0 |

*(12행)*

![Q10 실제 실행 화면](screenshots/Q10.png)

## Q11. 학생별 평균 점수 (평균 80점 이상만)

> 확인: AVG 와 GROUP BY, HAVING 으로 학생별 평균을 구하고 조건으로 거른다.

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

| student_name | exam_count | avg_point |
|---|---|---|
| 이서연 | 3 | 91.3 |
| 오서현 | 3 | 90.3 |
| 홍지민 | 1 | 89.0 |
| 장예린 | 2 | 88.5 |
| 김민준 | 3 | 83.7 |
| 정도윤 | 3 | 80.3 |

*(6행)*

![Q11 실제 실행 화면](screenshots/Q11.png)

## Q12. 강사별 시험 응시 건수 / 총점 / 평균 점수

> 확인: COUNT, SUM, AVG 를 함께 써서 강사 단위 성적 지표를 만든다.

```sql
SELECT t.name AS teacher_name,
       COUNT(sc.id)            AS exam_count,
       SUM(sc.point)           AS total_point,
       ROUND(AVG(sc.point), 1) AS avg_point
FROM teacher t
INNER JOIN course c     ON c.teacher_id = t.id
INNER JOIN enrollment e ON e.course_id = c.id
INNER JOIN score sc     ON sc.enrollment_id = e.id
GROUP BY t.id, t.name
ORDER BY avg_point DESC;
```

| teacher_name | exam_count | total_point | avg_point |
|---|---|---|---|
| 정유진 | 3 | 260 | 86.7 |
| 임태현 | 3 | 260 | 86.7 |
| 윤지후 | 2 | 168 | 84.0 |
| 박서준 | 8 | 668 | 83.5 |
| 장서아 | 2 | 167 | 83.5 |
| 최수빈 | 3 | 227 | 75.7 |
| 이도현 | 2 | 151 | 75.5 |
| 김하늘 | 3 | 220 | 73.3 |
| 강민석 | 2 | 146 | 73.0 |
| 조은채 | 2 | 133 | 66.5 |

*(10행)*

![Q12 실제 실행 화면](screenshots/Q12.png)

## Q13. 학교별 학생 수

> 확인: GROUP BY 로 학교별 인원을 세고 인원이 많은 순으로 정렬한다.

```sql
SELECT school, COUNT(*) AS student_count
FROM student
GROUP BY school
ORDER BY student_count DESC, school;
```

| school | student_count |
|---|---|
| 강남고 | 4 |
| 새봄중 | 4 |
| 한빛중 | 4 |
| 해든고 | 3 |

*(4행)*

![Q13 실제 실행 화면](screenshots/Q13.png)

## Q14. 전체 평균 점수보다 높은 시험 기록

> 확인: 서브쿼리로 전체 평균을 구해 WHERE 조건에서 비교한다.

```sql
SELECT s.name AS student_name, c.course_name, sc.point
FROM score sc
INNER JOIN enrollment e ON e.id = sc.enrollment_id
INNER JOIN student s    ON s.id = e.student_id
INNER JOIN course c     ON c.id = e.course_id
WHERE sc.point > (SELECT AVG(point) FROM score)
ORDER BY sc.point DESC
LIMIT 10;
```

| student_name | course_name | point |
|---|---|---|
| 이서연 | 중등 수학 기초 | 98 |
| 장예린 | 국어 문법 정리 | 97 |
| 이서연 | 중등 수학 기초 | 95 |
| 오서현 | 고등 화학 I | 94 |
| 임건우 | 파이썬 코딩 입문 | 93 |
| 오서현 | 고등 화학 I | 92 |
| 김민준 | 중등 수학 기초 | 91 |
| 최유나 | 파이썬 코딩 입문 | 90 |
| 홍지민 | 고등 수학 심화 | 89 |
| 김민준 | 중등 수학 기초 | 88 |

*(10행)*

![Q14 실제 실행 화면](screenshots/Q14.png)

## Q15. enrollment.student_id 인덱스 생성

> 확인: 학생별 수강 조회에 쓰이는 FK 컬럼에 인덱스를 만들고, 실행 계획에서 사용 여부를 본다.

> 적용 이유: student_id 는 JOIN/WHERE 에 자주 쓰여 전체 스캔 대신 인덱스 탐색을 하도록 하기 위함.

> [SQLite 전용] EXPLAIN QUERY PLAN 은 SQLite 문법이다.

```sql
CREATE INDEX IF NOT EXISTS idx_enrollment_student_id ON enrollment (student_id);
EXPLAIN QUERY PLAN
SELECT * FROM enrollment WHERE student_id = 5;
```

*(실행 완료)*

| id | parent | notused | detail |
|---|---|---|---|
| 3 | 0 | 0 | SEARCH enrollment USING INDEX idx_enrollment_student_id (student_id=?) |

*(1행)*

![Q15 실제 실행 화면](screenshots/Q15.png)

## Q16. 시험 점수 정정 (UPDATE)

> 확인: 채점 오류로 7번 점수를 58 -> 62 로 수정하고 변경 전/후를 조회한다.

```sql
SELECT id, point FROM score WHERE id = 7;
UPDATE score SET point = 62 WHERE id = 7;
SELECT id, point FROM score WHERE id = 7;
```

| id | point |
|---|---|
| 7 | 58 |

*(1행)*

*(실행 완료, 영향 행 수: 1)*

| id | point |
|---|---|
| 7 | 62 |

*(1행)*

![Q16 실제 실행 화면](screenshots/Q16.png)

## Q17. 수강 신청이 없는 학생 삭제 (DELETE)

> 확인: 자식 데이터가 없는 15번 학생을 삭제하고 전/후 인원수를 비교한다 (FK 위반 없이 삭제 가능).

```sql
SELECT COUNT(*) AS student_count_before FROM student;
DELETE FROM student
WHERE id = 15
  AND id NOT IN (SELECT student_id FROM enrollment);
SELECT COUNT(*) AS student_count_after FROM student;
```

| student_count_before |
|---|
| 15 |

*(1행)*

*(실행 완료, 영향 행 수: 1)*

| student_count_after |
|---|
| 14 |

*(1행)*

![Q17 실제 실행 화면](screenshots/Q17.png)
