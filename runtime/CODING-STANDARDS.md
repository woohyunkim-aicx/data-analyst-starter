# CODING-STANDARDS — 분석가용 코드 표준

분석가가 자주 만드는 코드 (SQL · Python · 노트북) 의 표준. 가독성·재현성·협업 기준.

---

## 명명 규칙

### Python / pandas
- 변수: `snake_case` (`active_rider_count`)
- DataFrame: `df`, `df_<목적>` (`df_riders`, `df_orders`)
- 상수: `UPPER_SNAKE_CASE` (`MIN_ACTIVE_DAYS = 7`)
- 컬럼명: `snake_case`, 한글 컬럼은 backtick 또는 그대로

### SQL
- 컬럼·테이블: `snake_case`
- 임시 alias: `t`, `r`, `o` 같은 짧은 alias 보다 `riders`, `orders` 권장 (가독성)
- CTE: `WITH active_riders AS (...)` — 의미 있는 이름

### 노트북 (.ipynb)
- 파일명: `analysis_<주제>_<날짜>.ipynb` (예: `analysis_rider_churn_2026-04.ipynb`)
- 셀 마다 한국어 주석으로 목적 1줄

---

## 노트북 셀 구조 (표준)

```python
# Cell 1: 환경
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
plt.rcParams['font.family'] = 'AppleGothic'
plt.rcParams['axes.unicode_minus'] = False
pd.set_option('display.max_columns', 60)
```

```python
# Cell 2: 상수·설정
ANALYSIS_DATE = '2026-04-26'
DATA_FRESHNESS = 'D-1'
TIMEZONE = 'Asia/Seoul'
MIN_SAMPLE = 30   # 셀당 최소 표본
```

```python
# Cell 3: 데이터 로드
df = pd.read_parquet('rides_april.parquet')
print(f"Shape: {df.shape}")
print(f"기간: {df['created_at'].min()} ~ {df['created_at'].max()}")
```

```python
# Cell 4: 데이터 검증
assert df['rider_id'].notna().all(), "rider_id 결측 발견"
assert df['order_amount'].min() >= 0, "음수 금액 발견"
print(df.info())
print(df.isna().mean().sort_values(ascending=False).head())
```

```python
# Cell 5+: 가공·분석·시각화 (각 가설별로 분리)
```

```python
# 마지막 셀: 결론
"""
결론:
1. ...
2. ...

다음 액션:
- ...
"""
```

순서 섞이면 재실행 시 오류 / 재현성 깨짐 (R10).

---

## 결측 처리 표준

| 결측 유형 | 처리 |
|---|---|
| <5%, 무작위 | 평균/중앙값 채움 또는 drop |
| 의미 있음 (예: '결제 안 됨') | 별도 카테고리 (`'NA_INTENT'`) 명시 |
| 시간 컬럼 결측 | 추적 + drop, 분석 한계 명시 |
| ≥30% | 컬럼 제외 검토 |

처리 결정 항상 노트북에 주석으로 명시 (왜 이 처리?).

---

## SQL 표준

### 가독성
```sql
-- ✅ 들여쓰기 + 줄바꿈
SELECT
  region,
  hour,
  COUNT(*) AS order_count,
  AVG(order_amount) AS avg_amount
FROM rides
WHERE _PARTITIONDATE BETWEEN '2025-04-01' AND '2025-04-30'
  AND region IN ('서울', '부산')
GROUP BY region, hour
ORDER BY region, hour;
```

### 항상 포함
- `WHERE` 절에 파티션 컬럼 (BQ/Spark 비용 절감)
- `LIMIT` (탐색 단계)
- 집계 함수 결과 alias (`AS xxx`)
- 시간 컬럼 KST 변환 (R1)
- `SAFE_DIVIDE` 또는 `CASE WHEN denom = 0` (R2)

### 절대 금지
- `SELECT *` (필요한 컬럼만)
- 하드코딩된 PII (휴대폰 등 — hook 차단)
- 윈도우 없는 `ORDER BY` 큰 테이블 (성능 폭발)

---

## Period-over-period 가드 (R2 강제)

```python
# ✅
def safe_change_rate(curr, prev):
    if prev == 0 or pd.isna(prev):
        return None
    return (curr - prev) / prev

df['wow'] = df.apply(lambda r: safe_change_rate(r['curr'], r['prev']), axis=1)
```

```sql
-- ✅ BigQuery
SAFE_DIVIDE(curr - prev, prev) AS wow_rate

-- ✅ Presto/Trino
IF(prev = 0, NULL, CAST(curr - prev AS DOUBLE) / prev) AS wow_rate
```

---

## 시각화 표준

### 색상
- 1개 시리즈: 회사 브랜드 색 또는 디폴트
- 비교 (A vs B): 대조 색 (파랑·주황)
- 시간 추세: 단색 + 음영 신뢰구간
- 색 의미 일관성 (A 는 항상 같은 색)

### 한글 폰트
```python
plt.rcParams['font.family'] = 'AppleGothic'  # macOS
# 'Malgun Gothic'  # Windows
# 'NanumGothic'  # Linux (apt install fonts-nanum)
plt.rcParams['axes.unicode_minus'] = False
```

### 라벨
- 축 라벨 한국어 OK
- 단위 명시 (`주문 수 (건)`, `매출 (원)`)
- 시간 축에 KST 명시

---

## 함수 길이

- 분석 함수: 50줄 이내 권장
- 50줄 초과 시 단계별 함수 분리 (`load_data`, `clean`, `analyze`, `visualize`)
- 노트북 셀: 30줄 이내 권장

---

## 재현성 체크리스트

분석 노트북 commit 전:
- [ ] 처음부터 끝까지 재실행 → 동일 결과
- [ ] 사용한 데이터 파일·테이블 명시
- [ ] 추출 시점 (KST) 명시
- [ ] 외부 변수·필터 조건 명시
- [ ] 결론·다음 액션 셀 작성
- [ ] PII 노출 컬럼 마스킹 또는 drop
