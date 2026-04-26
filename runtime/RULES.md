# ANALYST-RULES — Hard Feedback (영구 규칙)

분석가가 반복 실수하는 항목을 영구 기록. 이 규칙은 사용자에 무관하게 모든 분석가 작업에 적용.

이 파일은 PROFILE.md 가 import 하므로, 글로벌 CLAUDE.md 에 PROFILE.md import 한 줄 있으면 매 세션 자동 로드.

---

## R1. 타임존 명시 (KST)

DW 디폴트가 UTC 인 경우가 많음. 시간 컬럼 다룰 때 **반드시** KST 명시:

```sql
-- ❌ 모호
SELECT DATE(created_at) AS d FROM rides

-- ✅ 명시
SELECT DATE(created_at AT TIME ZONE 'Asia/Seoul') AS d_kst FROM rides
-- BigQuery: DATETIME(created_at, 'Asia/Seoul')
```

PROFILE.md / 메트릭 합의서에도 타임존 명시.

## R2. 분모 0 가드 (period-over-period)

WoW / MoM / YoY 변화율 계산 시 분모 0 → Infinity / NaN. 항상 가드:

```python
# ❌ 위험
change = (curr - prev) / prev

# ✅ 안전
change = None if prev == 0 else (curr - prev) / prev
```

```sql
-- BigQuery
SAFE_DIVIDE(curr - prev, prev) AS change_rate
-- Presto
IF(prev = 0, NULL, CAST(curr - prev AS DOUBLE) / prev)
```

## R3. p-hacking 금지

- 가설은 **데이터 보기 전** 결정
- 사후에 메트릭 변경 X (특히 A·B 테스트)
- 사전 정의한 sample size 도달 후만 결정 (peeking 금지)
- 10개 메트릭 중 1개 유의 = Multiple testing 함정 → Bonferroni / Holm 보정

## R4. 통계적 유의 ≠ 실무적 의미

- p-value 만 보고 결정 X
- **효과 크기 + 신뢰구간** 함께 보기
- n 매우 크면 작은 차이도 유의 → ROI 같이 판단

## R5. 정의 합의 후 분석 시작

- "활성 라이더" 같은 메트릭은 회사·팀마다 정의 다름
- `/metric-agreement` 로 PM 과 정의 합의 → 그 다음 SQL 작성
- 합의 없이 분석 진행 시 결과 해석 논쟁으로 1주일 낭비 가능

## R6. 외부 변수 컨파운더 명시

분석 시 항상 고려해야 할 외부 변수 (특히 라이더 도메인):
- 날씨 (강수·기온)
- 요일 / 평일·주말
- 휴일·연휴
- 이벤트 (스포츠·콘서트·축제)
- 동시 진행 인센티브 / 프로모션
- 경쟁사 활동

분석 결과 보고 시 "이 변수들 영향 분리했음" 명시 또는 "분리 못 함, 한계 명시" 로 솔직히.

## R7. PII 절대 외부 LLM 금지

- 휴대폰·주민번호·이메일·계좌·실명 raw 상태로 프롬프트·파일·외부 전송 X
- hook 이 1차 차단, 분석가가 2차 가드
- 일시 우회 `PII_OK.flag` 사용 시 세션 종료 후 즉시 삭제
- 의심 시 `/pii-scan` + 마스킹 (`pii-masking-rules` skill)

## R8. 데이터 출처 명시

분석 결과에 **항상**:
- 사용한 테이블·뷰 이름
- 데이터 신선도 (실시간 / D-1 / D-7)
- 추출 시점 (KST)
- 표본 수

이 정보 없으면 결과 재현·검증 불가능.

## R9. 잘못된 추측 금지

- 메트릭 정의 모르면 **사용자에게 물어보기** (잘못된 추측 X)
- DW 테이블 모르면 SQL 작성 전 확인
- "아마 이런 의미일 것" 같은 표현 금지 — 명시적으로 모름 인정

## R10. 노트북 셀 구조 표준

분석 노트북 (.ipynb) 작성 시 셀 순서:
1. 라이브러리 import + 환경 설정 (한국어 폰트 등)
2. 데이터 로드
3. 데이터 검증 (shape, dtype, 결측)
4. 가공·필터
5. 분석·시각화
6. 결론·다음 액션

순서 섞이면 재실행 시 오류 / 재현성 깨짐.

---

## 우선순위 충돌 시

User explicit instruction > ANALYST-RULES > skill 가이드 > 디폴트

사용자가 "이 케이스만 R5 무시" 같이 명시하면 따름. 명시 없으면 위 규칙 따름.
