# PIPELINES — 분석가 워크플로우 체인

자주 쓰는 분석 흐름을 명시적 chain 으로. 한 단계 결과를 다음 단계 입력으로.

---

## P1. 새 분석 주제 시작 chain

```
사용자: "왜 라이더 4월 활성률 떨어졌나"
↓
1. /metric-agreement 활성률
   → analysis-planner (opus) — PM 과 합의할 정의 1-pager
   → 사용자가 PM 에게 공유 (수동)
   → 합의 답변 받음
↓
2. /analysis-brief 라이더 4월 활성률
   → analysis-planner (opus) — 가설·세그먼트·지표·실험 8섹션
↓
3. /sql-help <가설별 SQL>
   → sql-mentor (sonnet) — DW dialect 맞춰 작성·디버깅
↓
4. /eda <쿼리 결과 CSV>
   → pii-sentinel → eda-runner (sonnet) — EDA 노트북
↓
5. statistical-tests skill (가설 검증)
↓
6. /notion-export + /slack-summary (보고)
   → 6.5 /pre-share — PII + 정의 + 출처 체크
```

## P2. A·B 테스트 분석 chain

```
사용자: "A/B 결과 분석해줘"
↓
1. /metric-agreement primary + guardrail
   (사후 메트릭 변경 = p-hacking — R3)
↓
2. /sql-help — 그룹별 메트릭 추출 SQL
↓
3. statistical-tests skill
   - SRM 체크 (chi-square)
   - 2-proportion z-test 또는 t-test
   - 효과 크기 (Cohen's d / Cramer's V)
   - 95% 신뢰구간
   - guardrail 메트릭 검증
↓
4. /analysis-brief — 결정 분기 (ship / 확장 / 철회)
↓
5. /pre-share → /slack-summary (의사결정자 공유)
```

## P3. 대용량 데이터 분석 chain

```
사용자: pandas 메모리 터짐
↓
1. large-data-patterns skill — 의사결정 트리
   - 1GB 이하: dtype 최적화
   - 1-10GB: parquet + polars
   - >10GB: DW 안에서 SQL 끝내고 결과만 다운
↓
2. parquet 변환 (한 번만)
↓
3. polars / duckdb / dask 코드 (사용자 실행)
↓
4. /eda <집계 결과> — 작아진 결과로 EDA
```

## P4. PII 안전 chain

```
사용자: raw 데이터 받아서 분석
↓
1. /pii-scan <파일> — 어느 컬럼에 PII 있나
↓
2. pii-masking-rules skill — 마스킹 코드 스니펫
↓
3. 사용자가 마스킹 적용 → 새 파일 생성
↓
4. /eda <마스킹된 파일> — 안전하게 EDA
↓
5. 분석 결과 → /pre-share — 결과에도 PII 안 새는지 재확인
```

## P5. Zeppelin → 클로드 코드 chain

```
사용자: Zeppelin .json 노트
↓
1. /zeppelin-import <파일> — 셀별 .py / .sql 분리
↓
2. /pii-scan <분리된 파일들> — 결과 데이터 PII 확인
↓
3. 셀별로 /sql-help 또는 /eda
↓
4. 정리된 코드 git commit (옵션)
```

## P6. 학습 모드 chain (코드 모를 때)

```
사용자: "X 함수 뭐예요?"
↓
1. data-explainer (sonnet) — 한국어 친절 설명
   - 핵심 1줄
   - 작동 방식
   - 실전 예제 (5줄)
   - 비슷한 함수와 비교
↓
2. (옵션) 학습 다음 단계 1개 제안
```

---

## 중간 단계 건너뛰기 금지

P1 의 1번 (정의 합의) 건너뛰고 SQL 바로 짜면 → 결과 나온 후 PM 이 "그게 내가 알고 싶은 거 아닌데" 로 1주 낭비.

P2 의 1번 (사전 메트릭 합의) 건너뛰고 사후 메트릭 변경하면 → p-hacking 으로 결과 무효.

순서가 비효율로 보여도 **장기적으로 안전·빠름**.

## Pipeline 유연성

이 파이프라인들은 **권장 흐름**이지 강제 아님. 사용자가:
- 이미 합의된 메트릭 → 1번 skip OK
- 단순 ad-hoc 쿼리 → P1 의 1·2번 skip 가능

다만 skip 시 **명시적으로 결정** 하기 (생각 없이 skip 금지).
