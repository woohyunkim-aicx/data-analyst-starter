---
description: SQL 작성·디버깅·최적화 — 다중 dialect (BigQuery/Presto/Hive/Postgres) 한국어 친절 모드
argument-hint: [query 또는 파일경로 또는 자연어 요청]
---

# /sql-help — SQL 도우미

## 인자: $ARGUMENTS

위 인자가 비어있으면 사용자에게 한국어로 묻기:
1. 어떤 작업? (작성 / 디버깅 / 최적화 / 설명)
2. 쿼리 텍스트 또는 파일 경로

인자가 있으면 바로 다음 절차:

## 절차

1. **PROFILE.md 읽기** — DW 1순위 확인. 없으면 사용자에게 dialect 묻기.
2. **`sql-mentor` 에이전트** 호출 — 작업 종류 + 쿼리 + dialect 전달
3. 에이전트 결과를 한국어로 친절히 설명 (코드 학습 모드 — 왜 그렇게 짰는지, 어떤 함수가 핵심인지)
4. 최적화 제안이 있으면 **변경 전/후 비교**로 출력

## 주의

- PII 가 쿼리 안에 있으면(예: `WHERE phone = '010-1234-5678'`) hook이 차단합니다 — 마스킹 후 재시도 안내
- BigQuery 비용 추정이 필요하면 dry-run 명령(`bq query --dry_run`) 사용 안내
- Spark/Hive 의 경우 Zeppelin 환경에서 어떻게 실행할지 한 줄 안내

## 예시

```
/sql-help 이 쿼리 GROUP BY가 너무 느려요: SELECT region, COUNT(*) FROM rides WHERE date >= '2025-01-01' GROUP BY region
```
→ 파티션 활용·클러스터링·approximate count 등 dialect별 제안.

```
/sql-help 라이더 7일 활성률을 코호트별로 보고 싶어
```
→ 정의 확인 (PROFILE.md 도메인 메트릭) → SQL 초안 → 한국어 설명.
