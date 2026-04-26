# Workflow Recipes

자주 쓰는 흐름을 한 줄 요약.

## 1. SQL 디버깅 → Notion 공유

```
/sql-help <에러 또는 느린 쿼리>
→ 문제 파악 + 한국어 설명
→ 수정 SQL 받기
→ /notion-export <분석 결과>
→ Notion 페이지에 붙여넣기
```

## 2. Redash 결과 → EDA → Slack 보고

```
1. Redash 화면에서 "Download as CSV"
2. /pii-scan ~/Downloads/result.csv (PII 검사)
3. /eda ~/Downloads/result.csv (EDA 노트북 생성)
4. 노트북 실행 → 결과 마크다운 만들기
5. /slack-summary <결과> → 슬랙에 붙여넣기
```

## 3. Zeppelin 노트 가져와서 코드 정리

```
1. Zeppelin 노트 → "Export this note" → .json 다운로드
2. /zeppelin-import ~/Downloads/note.json
3. 분리된 셀 파일들에 대해 /sql-help 또는 /eda
4. 정리된 코드 파일을 git 에 commit
```

## 4. 분석 주제 발굴 → 1-pager → 가설 검증

```
1. /analysis-brief 라이더 4월 활성률 떨어진 원인
   → 가설 3개 + 세그먼트 + 지표 + 데이터 소스
2. 1-pager 마크다운 받음
3. 가설별 SQL: /sql-help 코호트별 활성률 ...
4. EDA: /eda ~/Downloads/cohort_result.csv
5. 결론을 /notion-export + /slack-summary 두 가지 형식으로
```

## 5. PII 들어있는 raw 데이터 안전하게 EDA

```
1. /pii-scan rides_raw.csv → 어느 컬럼에 PII 있는지 확인
2. pandas 마스킹 코드 받기 (pii-masking-rules 스킬)
3. 마스킹 적용 → rides_masked.csv 생성
4. /eda rides_masked.csv → 안전하게 분석
```

## 6. A/B 테스트 결과 분석

```
1. /analysis-brief 인센티브 X 정책 효과
   → 1-pager (가설 + 메트릭 + 설계 체크리스트)
2. 데이터 추출 SQL: /sql-help A/B 그룹 비교 ...
3. 통계 분석: /eda 결과CSV
4. 결론 + 결정: /notion-export → 정책 결정자에게 공유
```

## 7. SQL 학습 (모르는 함수)

```
data-explainer 에이전트가 자동 호출됨:

"BigQuery 의 APPROX_QUANTILES 가 뭐예요?"
→ 한국어 친절 설명 + 일반 PERCENTILE_CONT 와 차이 + 비용·정확도 트레이드오프
```

## 8. 정기 보고 자동화 (수동 단계 + 클로드 도움)

```
1. 매주 월요일: 동일 SQL 실행 (Redash/Zeppelin) → CSV 다운로드
2. /eda 로 표준 EDA → 노트북 실행
3. /slack-summary 로 정형 메시지 → 정해진 슬랙 채널 (수동 붙여넣기)
4. 1주 패턴 비교는 직접 — 클로드는 시간차 메모리 X
```

## 자주 막히는 곳 + 해결

| 증상 | 해결 |
|---|---|
| PII 차단 너무 자주 | `/das-config` 로 강도 조절 또는 `PII_OK.flag` |
| 한국어 설명이 너무 짧음 | 명령에 "신입에게 가르치듯이 자세히" 추가 |
| dialect 추정 틀림 | SQL 첫 줄에 `-- BigQuery` 같은 주석 추가 |
| Notion 표가 깨짐 | 셀 안 줄바꿈을 `<br>` 로 변경 |
| 슬랙 굵게 안 됨 | `**굵게**` (X) → `*굵게*` (O) |
