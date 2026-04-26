# SKILL-PRIORITY — 스킬 사용 우선순위

여러 스킬이 동시에 적용 가능할 때, 어떤 순서로 적용할지.

---

## 핵심 원칙

> **Process skills 먼저, Implementation skills 나중**

분석은 절반이 사고. 실행 전에 정의·기획·설계가 먼저.

---

## 우선순위 표

### 1순위: Process (생각·기획)
- `metric-agreement-template` — 메트릭 정의 합의
- `analyst-frameworks` — 가설 트리, OST, A·B 설계
- `analysis-brief-template` — 1-pager 작성

### 2순위: Implementation (실행)
- `bigquery-patterns` / `presto-trino-patterns` / `spark-sql-patterns` — SQL 작성
- `pandas-eda` — EDA 자동화
- `large-data-patterns` — 대용량 처리
- `redash-zeppelin-bridge` — 외부 도구 import/export

### 3순위: Analysis (해석)
- `statistical-tests` — 결과 통계 검정·해석

### 4순위: Output (공유)
- `notion-export-format` — Notion 마크다운
- `slack-summary-format` — 슬랙 메시지

### 항상 적용 (가드)
- `pii-masking-rules` — PII 차단 (모든 단계)
- `delivery-domain-glossary` — 도메인 메트릭 정의 참조 (모든 단계)

---

## 흐름 예시

### "왜 X 떨어졌나" 질문
1. metric-agreement-template (정의 모호 시)
2. analyst-frameworks (가설 트리)
3. analysis-brief-template (1-pager)
4. SQL 패턴 스킬 (실행)
5. pandas-eda + statistical-tests (해석)
6. notion/slack-summary (공유)

### "이 함수 뭐예요" 학습 질문
- 1순위 skip → data-explainer 에이전트만

### A·B 결과 해석
1. metric-agreement-template (사전 합의 확인)
2. statistical-tests (검정)
3. analysis-brief-template (결정 분기)
4. slack-summary-format (의사결정자 공유)

---

## 우선순위 위반 시

- Process 단계 건너뛰면 결과 해석 논쟁으로 1주일 낭비
- 가드 skip 하면 PII 사고 가능
- 주문 변경은 사용자 명시적 결정으로만
