---
name: pandas-eda
description: pandas 기반 EDA 표준 워크플로우 — 한국어 폰트, 결측·이상치, 시간 추세, 시각화 가이드.
---

# Pandas EDA Workflow

## 표준 셀 구조 (Jupyter)

```python
# 1. 환경 + 한국어 폰트
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
plt.rcParams['font.family'] = 'AppleGothic'  # macOS / 'Malgun Gothic' on Win
plt.rcParams['axes.unicode_minus'] = False
pd.set_option('display.max_columns', 60)
pd.set_option('display.width', 200)
```

## 첫 탐색

```python
df = pd.read_csv('rides.csv', parse_dates=['created_at'])
print(df.shape)
df.head()
df.info()
df.describe(include='all').T
df.isna().mean().sort_values(ascending=False).head(20)  # 결측 비율
```

## 수치형 분포

```python
num_cols = df.select_dtypes(include='number').columns
df[num_cols].hist(bins=40, figsize=(14, 10), layout=(-1, 4))
plt.tight_layout()

# 이상치 (IQR)
def iqr_outliers(s):
    q1, q3 = s.quantile([0.25, 0.75])
    iqr = q3 - q1
    return ((s < q1 - 1.5*iqr) | (s > q3 + 1.5*iqr)).sum()

for c in num_cols:
    print(f"{c}: 이상치 {iqr_outliers(df[c])}건")
```

## 범주형

```python
cat_cols = df.select_dtypes(include='object').columns
for c in cat_cols:
    n = df[c].nunique()
    print(f"{c}: {n} unique")
    if n <= 30:
        print(df[c].value_counts().head(10))
```

## 시간 추세 (배달 도메인 권장 패턴)

```python
df['date'] = df['created_at'].dt.date
df['hour'] = df['created_at'].dt.hour
df['dow']  = df['created_at'].dt.day_name()

# 시간×요일 히트맵
pivot = df.pivot_table(index='hour', columns='dow', values='order_id', aggfunc='count')
sns.heatmap(pivot, annot=True, fmt='d', cmap='YlOrRd')
plt.title('시간×요일 주문 수')
```

## 결측 처리 결정 가이드

| 결측 유형 | 처리 |
|---|---|
| 5% 이내, 무작위 | 평균/중앙값 채움 또는 drop |
| 의미 있음 (예: '결제 안 됨') | 별도 카테고리 'NA_INTENT' |
| 시간 컬럼 결측 | 추적·드롭 (분석 신뢰도 영향) |
| 30%+ | 컬럼 제외 검토 또는 모델링용 별도 처리 |

## 마스킹 (PII)

```python
import re
df['phone_masked'] = df['phone'].astype(str).str.replace(
    r'(\d{3})\d{4}(\d{4})', r'\1XXXX\2', regex=True
)
df['rider_id_hash'] = pd.util.hash_pandas_object(df['rider_id'], index=False).astype(str).str[:12]
```

## 라이더 도메인 강력 추천 시각화

- **시간×지역 히트맵**: `pivot_table(index='hour', columns='region', values='match_rate', aggfunc='mean')`
- **코호트 유지율**: 가입 주차 × 활성 주차 매트릭스
- **인입 vs 공급 라인 차트**: 두 라인 + 격차 영역 음영
