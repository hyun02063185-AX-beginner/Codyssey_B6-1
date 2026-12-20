# B6-1 실제 SQL 실행 증빙

2026-12-20, Windows / Python 3.14.6 / SQLite 3.50.4에서 [기존 스키마](../sql/01_schema.sql) → [샘플 데이터](../sql/02_sample_data.sql) → [원본 Q01~Q17](../sql/03_queries.sql) 순서로 새 `:memory:` DB에 실행했다. FK 검사 ON을 확인했으며 Q16·Q17은 마지막에 수행했다. FK OFF 실험은 별도 메모리 연결에서 롤백했다.

**실행 화면**은 [peer_review.py](../scripts/peer_review.py)가 Python의 SQLite 연결에서 실제 SQL을 실행한 직후 SQL 문, 반환 행 또는 오류·영향 행 수를 Tk 창에 출력하고 Pillow `ImageGrab`으로 실제 화면의 창 영역을 캡처한 PNG다. 기존 자동 생성 [텍스트 결과](query_results.md)는 유지하며 화면과 해설 링크는 이 문서에서 관리한다.

## Q01~Q17 대응표

| 원본 텍스트 결과 | 화면 캡처 | 실제 확인 내용 |
|---|---|---|
| [Q01](query_results.md#q01-중등-2학년-학생-목록) | [Q01.png](screenshots/Q01.png) | 중등 2학년 3행 |
| [Q02](query_results.md#q02-시험-점수-상위-5건) | [Q02.png](screenshots/Q02.png) | 상위 5건(98~93점) |
| [Q03](query_results.md#q03-성이-김인-학생-검색) | [Q03.png](screenshots/Q03.png) | 김민준, 김서윤 2행 |
| [Q04](query_results.md#q04-2026-10-01-이후-시험-기록-최신순) | [Q04.png](screenshots/Q04.png) | 10월 이후 10행 |
| [Q05](query_results.md#q05-학생별-수강-중인-수업-목록) | [Q05.png](screenshots/Q05.png) | 수강 26행 |
| [Q06](query_results.md#q06-수업별-과목과-담당-강사) | [Q06.png](screenshots/Q06.png) | 수업 정보 12행 |
| [Q07](query_results.md#q07-학생-이름--수업명--시험-점수) | [Q07.png](screenshots/Q07.png) | 성적표 10행 |
| [Q08](query_results.md#q08-수강-신청이-없는-학생) | [Q08.png](screenshots/Q08.png) | 문태양 1행 |
| [Q09](query_results.md#q09-수강생이-없는-수업) | [Q09.png](screenshots/Q09.png) | 영어 회화 1행 |
| [Q10](query_results.md#q10-수업별-수강생-수) | [Q10.png](screenshots/Q10.png) | 수업 12개, 영어 회화 0명 |
| [Q11](query_results.md#q11-학생별-평균-점수-평균-80점-이상만) | [Q11.png](screenshots/Q11.png) | 평균 80점 이상 6명 |
| [Q12](query_results.md#q12-강사별-시험-응시-건수--총점--평균-점수) | [Q12.png](screenshots/Q12.png) | 강사 10명 집계 |
| [Q13](query_results.md#q13-학교별-학생-수) | [Q13.png](screenshots/Q13.png) | 학교별 4행 |
| [Q14](query_results.md#q14-전체-평균-점수보다-높은-시험-기록) | [Q14.png](screenshots/Q14.png) | 상위 10건(98~88점) |
| [Q15](query_results.md#q15-enrollmentstudent_id-인덱스-생성) | [Q15.png](screenshots/Q15.png) | 명시 인덱스 SEARCH 실행 계획 1행 |
| [Q16](query_results.md#q16-시험-점수-정정-update) | [Q16.png](screenshots/Q16.png) | 58 → 62점, 영향 1행 |
| [Q17](query_results.md#q17-수강-신청이-없는-학생-삭제-delete) | [Q17.png](screenshots/Q17.png) | 학생 15 → 14명, 영향 1행 |

## 추가 검증 화면

| 검증 | 증빙 | 실제 확인 내용 |
|---|---|---|
| 초기 구조 및 데이터 | [00-setup.png](screenshots/00-setup.png) | FK ON, 테이블 6개, FK 5개, 초기 행 수 15/10/10/12/26/30 |
| 날짜 타입 | [00-date-types.png](screenshots/00-date-types.png) | 등록일 15건, 수강일 26건, 시험일 30건의 저장 클래스 모두 `text` |
| 제약조건 | [01-integrity.png](screenshots/01-integrity.png) | FK 위반 INSERT/DELETE, PK, NOT NULL, UNIQUE, CHECK 오류와 최종 위반 0행 |
| FK 연결별 설정 | [02-fk-connection.png](screenshots/02-fk-connection.png) | 별도 연결에서 OFF 입력 성공, 위반 1행 검출, 롤백 후 0행, 원래 연결 ON |
| JOIN 비교 | [03-join-comparison.png](screenshots/03-join-comparison.png) | INNER 26행/14명, LEFT 27행/15명과 NULL |
| Q11 단계별 집계 | [Q11-steps.png](screenshots/Q11-steps.png) | HAVING 적용 전 14개 그룹의 건수·총점·평균 |
| Q14 중간값 | [Q14-steps.png](screenshots/Q14-steps.png) | 30건·2,400점·80점, 평균 초과 16건, JOIN 후 16건 |
| Q15 생성 전 | [Q15-before.png](screenshots/Q15-before.png) | UNIQUE 자동 인덱스 열 목록과 자동 인덱스 SEARCH |
| Q15 생성 후 | [Q15-after.png](screenshots/Q15-after.png) | 자동·명시 인덱스 2개 및 학생 5 수강 2건 |
| 변경 후 상태 및 재실행 | [04-final-state.png](screenshots/04-final-state.png) | Q16·Q17 후 FK 위반 0행, 새 메모리 DB에 점수 58점·학생 15명 |

## 재현 방법

```bash
# Windows: 저장소 루트에서 실행 (macOS에서는 python3 사용 가능)
python scripts/peer_review.py --all
# 단계별 실습
python -i scripts/peer_review.py
```

전체 화면 재캡처는 Windows의 실제 표시 가능한 데스크톱, Tk와 Pillow가 설치된 Python 환경에서 수행한다. `python scripts/peer_review.py --capture`를 실행하면 새 메모리 DB를 로드하고 기존 SQL을 순서대로 실행하면서 각 창을 실제로 캡처한다. 화면이 표시되는 환경에서 결과가 온전히 보이는지 확인한다. 화면 캡처 명령은 이 폴더의 증빙 PNG를 재생성한다.

## AI 평가 보완 근거

| 1차 FAIL 항목 | 보완 위치 | 확인 내용 |
|---|---|---|
| #5 실행 결과 캡처 | [Q01~Q17 대응표](#q01q17-대응표), [추가 검증 화면](#추가-검증-화면) | 원본 SQL과 실제 결과, 계획, 영향 행 수, 무결성 오류 |
| #8 데이터 타입 선택 이유 | [학습 노트 8장](../docs/mission_study.md#8장-데이터-타입-선택-이유) | 6개 테이블 25개 컬럼, DATE 선언과 TEXT 저장 실험 |
| #14 복잡한 쿼리 설명 | [학습 노트 9장](../docs/mission_study.md#9장-복잡한-쿼리-단계별-해설) | Q11 단계별 집계, Q14 6단계와 실측 수치, Q15 계획 비교 |
| #15 난관 및 해결 방법 | [학습 노트 10장](../docs/mission_study.md#10장-학습-및-문제-해결-기록) | FK 연결별 활성화, 제약조건 위반, JOIN 차이, 재실행 안전성 |

## 검수 기록

| 검수 대상 | 확인 결과 |
|---|---|
| 초기 설계·데이터 | 테이블 6개, FK 5개, 컬럼 25개, 행 수 15/10/10/12/26/30 |
| 원본 Q01~Q17 결과 | 기존 `run_queries.py`를 새 메모리 DB에서 별도 실행한 결과, Q15 계획의 `notused`가 0 → 62인 차이 외에 기존 텍스트와 일치 |
| 시연 재현성 | STEP 0~8의 Python 시연 명령 9개 블록을 순서대로 재실행, Q16·Q17 후 FK 위반 0행 및 초기 데이터 재생성 확인 |
| 문서와 캡처 | 상대 링크 및 앵커 119개 확인, 서로 다른 정상 PNG 27개 및 대응표 연결 확인 |
| 원본 보존 | 기준 `origin/main`의 SQL 3개, 기존 실행 스크립트, ERD, `query_results.md`와 일치 |

기존 11개 PASS 항목의 제출 근거인 원본 스키마, 샘플 데이터, 17개 쿼리 및 기존 자동 생성 결과 텍스트는 보존했다. 이번 문서는 1차 AI 평가 보완 자료이며 2차 평가 결과는 Owner 검토 후 확인한다.
