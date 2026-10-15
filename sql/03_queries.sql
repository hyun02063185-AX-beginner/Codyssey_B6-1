-- =====================================================================
-- 03_queries.sql : 핵심 쿼리 17개 (요구사항: 15개 이상)
-- DB: SQLite 3
-- 각 쿼리는 "-- [Qnn] 제목" 으로 시작하고, 바로 아래 주석 한 줄이 "무엇을 확인하는 쿼리인지" 설명이다.
-- UPDATE / DELETE 는 마지막에 배치해 앞쪽 조회 결과에 영향을 주지 않는다.
-- =====================================================================
PRAGMA foreign_keys = ON;

-- ---------------------------------------------------------------------
-- A. 기본 조회 (WHERE / ORDER BY / LIMIT / LIKE)
-- ---------------------------------------------------------------------

-- [Q01] 중등 2학년 학생 목록
-- 확인: WHERE 조건 두 개와 ORDER BY 로 특정 학년 학생을 이름순으로 조회한다.
SELECT id, name, school, school_level, grade
FROM student
WHERE school_level = '중등' AND grade = 2
ORDER BY name;

-- [Q02] 시험 점수 상위 5건
-- 확인: ORDER BY DESC 와 LIMIT 로 가장 높은 점수 5건을 뽑는다.
SELECT id, enrollment_id, exam_date, point
FROM score
ORDER BY point DESC
LIMIT 5;

-- [Q03] 성이 '김'인 학생 검색
-- 확인: LIKE 패턴 검색으로 이름 앞부분이 일치하는 학생을 찾는다.
SELECT id, name, email
FROM student
WHERE name LIKE '김%'
ORDER BY id;

-- [Q04] 2026-10-01 이후 시험 기록 (최신순)
-- 확인: 날짜 범위 조건(WHERE)과 최신순 정렬로 최근 시험 기록을 조회한다.
SELECT id, enrollment_id, exam_date, point
FROM score
WHERE exam_date >= '2026-10-01'
ORDER BY exam_date DESC, point DESC;

-- ---------------------------------------------------------------------
-- B. 조인 (INNER JOIN 4개 / LEFT JOIN 2개)
-- ---------------------------------------------------------------------

-- [Q05] 학생별 수강 중인 수업 목록
-- 확인: INNER JOIN 으로 student - enrollment - course 3개 테이블을 연결한다.
SELECT s.name AS student_name, c.course_name, c.weekday
FROM student s
INNER JOIN enrollment e ON e.student_id = s.id
INNER JOIN course c     ON c.id = e.course_id
ORDER BY s.id, c.id;

-- [Q06] 수업별 과목과 담당 강사
-- 확인: INNER JOIN 으로 course - subject - teacher 를 연결해 수업 정보를 한 번에 본다.
SELECT c.course_name, sb.name AS subject_name, t.name AS teacher_name, c.weekday
FROM course c
INNER JOIN subject sb ON sb.id = c.subject_id
INNER JOIN teacher t  ON t.id = c.teacher_id
ORDER BY c.id;

-- [Q07] 학생 이름 + 수업명 + 시험 점수
-- 확인: INNER JOIN 4개 테이블(student - enrollment - course - score)로 성적표 형태를 만든다.
SELECT s.name AS student_name, c.course_name, sc.exam_date, sc.point
FROM score sc
INNER JOIN enrollment e ON e.id = sc.enrollment_id
INNER JOIN student s    ON s.id = e.student_id
INNER JOIN course c     ON c.id = e.course_id
ORDER BY s.id, sc.exam_date
LIMIT 10;

-- [Q08] 수강 신청이 없는 학생
-- 확인: LEFT JOIN 후 NULL 인 행만 골라 연결 데이터가 없는 학생을 찾는다.
SELECT s.id, s.name, s.school
FROM student s
LEFT JOIN enrollment e ON e.student_id = s.id
WHERE e.id IS NULL;

-- [Q09] 수강생이 없는 수업
-- 확인: LEFT JOIN 으로 수강 기록이 하나도 없는 수업을 찾는다.
SELECT c.id, c.course_name, t.name AS teacher_name
FROM course c
LEFT JOIN enrollment e ON e.course_id = c.id
INNER JOIN teacher t   ON t.id = c.teacher_id
WHERE e.id IS NULL;

-- ---------------------------------------------------------------------
-- C. 집계 (COUNT / SUM / AVG + GROUP BY)
-- ---------------------------------------------------------------------

-- [Q10] 수업별 수강생 수
-- 확인: COUNT 와 GROUP BY 로 수업마다 몇 명이 수강하는지 센다 (수강생 0명 수업 포함).
SELECT c.course_name, COUNT(e.id) AS student_count
FROM course c
LEFT JOIN enrollment e ON e.course_id = c.id
GROUP BY c.id, c.course_name
ORDER BY student_count DESC, c.id;

-- [Q11] 학생별 평균 점수 (평균 80점 이상만)
-- 확인: AVG 와 GROUP BY, HAVING 으로 학생별 평균을 구하고 조건으로 거른다.
SELECT s.name AS student_name,
       COUNT(sc.id)          AS exam_count,
       ROUND(AVG(sc.point), 1) AS avg_point
FROM student s
INNER JOIN enrollment e ON e.student_id = s.id
INNER JOIN score sc     ON sc.enrollment_id = e.id
GROUP BY s.id, s.name
HAVING AVG(sc.point) >= 80
ORDER BY avg_point DESC;

-- [Q12] 강사별 시험 응시 건수 / 총점 / 평균 점수
-- 확인: COUNT, SUM, AVG 를 함께 써서 강사 단위 성적 지표를 만든다.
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

-- [Q13] 학교별 학생 수
-- 확인: GROUP BY 로 학교별 인원을 세고 인원이 많은 순으로 정렬한다.
SELECT school, COUNT(*) AS student_count
FROM student
GROUP BY school
ORDER BY student_count DESC, school;

-- ---------------------------------------------------------------------
-- D. 서브쿼리
-- ---------------------------------------------------------------------

-- [Q14] 전체 평균 점수보다 높은 시험 기록
-- 확인: 서브쿼리로 전체 평균을 구해 WHERE 조건에서 비교한다.
SELECT s.name AS student_name, c.course_name, sc.point
FROM score sc
INNER JOIN enrollment e ON e.id = sc.enrollment_id
INNER JOIN student s    ON s.id = e.student_id
INNER JOIN course c     ON c.id = e.course_id
WHERE sc.point > (SELECT AVG(point) FROM score)
ORDER BY sc.point DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- E. 인덱스
-- ---------------------------------------------------------------------

-- [Q15] enrollment.student_id 인덱스 생성
-- 확인: 학생별 수강 조회에 쓰이는 FK 컬럼에 인덱스를 만들고, 실행 계획에서 사용 여부를 본다.
-- 적용 이유: student_id 는 JOIN/WHERE 에 자주 쓰여 전체 스캔 대신 인덱스 탐색을 하도록 하기 위함.
-- [SQLite 전용] EXPLAIN QUERY PLAN 은 SQLite 문법이다.
CREATE INDEX IF NOT EXISTS idx_enrollment_student_id ON enrollment (student_id);
EXPLAIN QUERY PLAN
SELECT * FROM enrollment WHERE student_id = 5;

-- ---------------------------------------------------------------------
-- F. 데이터 수정 / 삭제 (파일 마지막에 배치)
-- ---------------------------------------------------------------------

-- [Q16] 시험 점수 정정 (UPDATE)
-- 확인: 채점 오류로 7번 점수를 58 -> 62 로 수정하고 변경 전/후를 조회한다.
SELECT id, point FROM score WHERE id = 7;
UPDATE score SET point = 62 WHERE id = 7;
SELECT id, point FROM score WHERE id = 7;

-- [Q17] 수강 신청이 없는 학생 삭제 (DELETE)
-- 확인: 자식 데이터가 없는 15번 학생을 삭제하고 전/후 인원수를 비교한다 (FK 위반 없이 삭제 가능).
SELECT COUNT(*) AS student_count_before FROM student;
DELETE FROM student
WHERE id = 15
  AND id NOT IN (SELECT student_id FROM enrollment);
SELECT COUNT(*) AS student_count_after FROM student;
