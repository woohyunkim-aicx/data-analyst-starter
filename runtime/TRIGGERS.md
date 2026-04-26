# TRIGGERS — Workflow 자동 트리거 매트릭스

특정 상황 감지 → 적절한 명령·스킬·에이전트 자동 제안. Claude Code 가 사용자 요청을 보고 이 표를 참조해 적절한 행동을 함.

---

## 데이터 입력 트리거

| 사용자 신호 | 자동 행동 |
|---|---|
| CSV 파일 경로·내용 언급 | `/pii-scan` (먼저) → `/eda` (PII 통과 시) |
| `~/Downloads/*.csv` 같은 BI 다운로드 | PII 의심 → 마스킹 안내 + EDA |
| Zeppelin export `.json` | `/zeppelin-import` |
| Redash query ID/URL | `/redash-fetch` |
| 큰 파일 (>1GB) 언급 | `large-data-patterns` 스킬 → polars/duckdb 추천 |
| pandas memory error | `large-data-patterns` 스킬 → chunking/parquet 변환 |

## 분석 작업 트리거

| 사용자 신호 | 자동 행동 |
|---|---|
| "왜 X 가 떨어졌나" 같은 큰 질문 | `/analysis-brief` 먼저 (1-pager) |
| "메트릭 정의" 모호 발견 | `/metric-agreement` 먼저 |
| "A/B 테스트 결과" 언급 | `statistical-tests` 스킬 → 검정 추천 + 해석 |
| "통계적으로 유의" 언급 | `statistical-tests` 스킬 → 효과 크기·신뢰구간 강조 |
| "코호트" / "retention" / "funnel" 언급 | `analyst-frameworks` 스킬 → 표준 패턴 |
| 가설 정리 필요 | `analyst-frameworks` 스킬 → 가설 트리 |

## SQL 작업 트리거

| 사용자 신호 | 자동 행동 |
|---|---|
| SQL 에러 / 느린 쿼리 | `/sql-help` → `sql-mentor` 에이전트 |
| BigQuery 비용 우려 | `bigquery-patterns` 스킬 → dry-run + 파티션 |
| dialect 모호 | PROFILE.md 의 DW 1순위 확인 → 없으면 사용자에게 묻기 |
| 윈도우 함수 / cohort 작성 | `bigquery-patterns` / `presto-trino-patterns` / `spark-sql-patterns` 스킬 |
| `WHERE phone = '010-...'` 같은 raw PII | hook 차단 + 마스킹 함수 제안 |

## 코드 학습 트리거

| 사용자 신호 | 자동 행동 |
|---|---|
| "X가 뭐예요?" 라이브러리·함수 질문 | `data-explainer` 에이전트 (한국어 친절) |
| "왜 이렇게 동작?" 메커니즘 질문 | `data-explainer` 에이전트 |
| 새로운 Python/R/SQL 함수 처음 사용 | 사용 예시 + 비슷한 함수 비교 안내 |

## 출력·공유 트리거

| 사용자 신호 | 자동 행동 |
|---|---|
| "Notion 에 정리" / "문서로" | `/notion-export` |
| "슬랙으로" / "보고" | `/slack-summary` |
| 분석 결과 공유 직전 | `/pre-share` 체크리스트 안내 (PII + 정의 + 출처) |
| "임원 보고" / "PM 공유" | `analysis-brief-template` 스킬 + 한국어 친절 톤 |

## 안전·정책 트리거

| 사용자 신호 | 자동 행동 |
|---|---|
| 한국 휴대폰·주민번호·이메일 패턴 감지 | hook 자동 차단 + 마스킹 안내 |
| `curl` / `gh` / `aws s3 cp` + 파일 첨부 | hook 검사 (PII 포함 시 차단) |
| "테스트 환경" / "샘플 데이터" 언급 | PII_OK.flag 우회 가능 안내 |
| 회사 외부 채널 공유 의도 | `/pre-share` 강제 권장 |

## 메모리 트리거

| 사용자 신호 | 자동 행동 |
|---|---|
| "전에 분석했던" / "지난번 결과" | `/das-memory recall <query>` |
| 새로 배운 것 / 자주 듣는 피드백 | `/das-memory add feedback` 권장 |
| 진행중 분석 정리 | `/das-memory add project` 권장 |
| 회사 wiki/대시보드 위치 알게 됨 | `/das-memory add reference` 권장 |

## 우선순위 (충돌 시)

여러 트리거 동시 매치 시:
1. **PII / 안전** 가장 우선 (hook 차단 + 마스킹)
2. **정의 합의** 다음 (`/metric-agreement`)
3. **분석 기획** (`/analysis-brief`)
4. **실행** (SQL / EDA / 시각화)
5. **출력·공유** (Notion / Slack / 사전 체크)

이 순서를 어기면 사고 발생 가능 (PII 사고, 정의 논쟁 등).
