---
name: statistical-tests
description: 분석가가 자주 헷갈리는 통계 검정 — t-test, chi-square, A·B 결과 해석, 신뢰구간, p-value 함정. 입력 데이터 형태 → 검정 추천 + 결과 해석 프레임워크.
---

# Statistical Tests for Analysts

분석가가 자주 헷갈리는 통계 검정을 한국어로 친절히. 각 검정마다: **언제 쓰나 → 가정 → 코드 → 해석 → 함정**.

## 빠른 의사결정 트리

```
비교할 게 무엇인가?
├─ 평균 (수치)
│   ├─ 2그룹 비교 → t-test (독립/짝지은)
│   ├─ 3+그룹 비교 → ANOVA + 사후검정
│   └─ 정규분포 의심 → Mann-Whitney / Kruskal-Wallis (비모수)
├─ 비율 (이진)
│   ├─ 1 그룹 vs 기준값 → 1-proportion z-test
│   ├─ 2 그룹 비교 → 2-proportion z-test 또는 chi-square (2×2)
│   └─ R×C 표 → chi-square test of independence
├─ 분포 자체 → Kolmogorov-Smirnov
└─ 시간 → Cox / Kaplan-Meier (생존)
```

## 1. 독립 t-test (두 그룹 평균 비교)

**언제**: A·B 테스트 두 그룹의 평균값(주문 금액·세션 시간 등) 차이.

**가정**:
- 각 그룹 정규분포 (n>30 이면 중심극한정리로 완화)
- 분산 동일 가정 X → Welch's t-test (디폴트)

**코드 (Python)**:
```python
from scipy import stats
result = stats.ttest_ind(group_a['order_amount'], group_b['order_amount'], equal_var=False)
print(f"t={result.statistic:.3f}, p={result.pvalue:.4f}")

# 효과 크기 (Cohen's d)
import numpy as np
def cohens_d(a, b):
    pooled_std = np.sqrt((a.var() + b.var()) / 2)
    return (a.mean() - b.mean()) / pooled_std
print(f"Cohen's d = {cohens_d(group_a['order_amount'], group_b['order_amount']):.3f}")
# |d| 해석: 0.2=작음, 0.5=중간, 0.8=큼
```

**해석**:
- p < 0.05 → "통계적으로 유의" — 그러나 이게 **"실무적으로 의미 있다"는 뜻은 아님**
- 효과 크기(Cohen's d, 평균 차이의 신뢰구간) 같이 봐야 함
- n 이 매우 크면 작은 차이도 유의해짐 → "실무적 유의성"으로 다시 판단

## 2. Chi-square (이진/범주형 비율)

**언제**: A·B 두 그룹의 전환율(Yes/No) 차이. 또는 R×C 분할표.

**코드**:
```python
from scipy.stats import chi2_contingency
# 2×2 표: [[A 전환, A 비전환], [B 전환, B 비전환]]
table = [[100, 900], [120, 880]]
chi2, p, dof, expected = chi2_contingency(table)
print(f"chi2={chi2:.3f}, p={p:.4f}, dof={dof}")

# 효과 크기 (Cramer's V)
import numpy as np
n = sum(sum(row) for row in table)
v = np.sqrt(chi2 / (n * (min(len(table), len(table[0])) - 1)))
print(f"Cramer's V = {v:.3f}")
```

**가정**: 각 셀 기대빈도 ≥ 5. 작으면 Fisher's exact test.

## 3. 2-proportion z-test (비율 비교 직접)

**언제**: 위와 동일하지만 효과 크기·신뢰구간을 더 명확히.

**코드**:
```python
from statsmodels.stats.proportion import proportions_ztest, proportion_confint
counts = [100, 120]      # 전환 수
nobs   = [1000, 1000]    # 시도 수
stat, p = proportions_ztest(counts, nobs)
ci_a = proportion_confint(counts[0], nobs[0], alpha=0.05, method='wilson')
ci_b = proportion_confint(counts[1], nobs[1], alpha=0.05, method='wilson')
print(f"A 전환율: {counts[0]/nobs[0]:.3%} (95% CI {ci_a[0]:.3%}~{ci_a[1]:.3%})")
print(f"B 전환율: {counts[1]/nobs[1]:.3%} (95% CI {ci_b[0]:.3%}~{ci_b[1]:.3%})")
print(f"차이의 p-value: {p:.4f}")
```

A·B 보고에서 **신뢰구간을 항상 함께** — p-value만 보여주면 의사결정자가 "효과가 얼마인지" 판단 어려움.

## 4. ANOVA (3+ 그룹 평균)

```python
from scipy.stats import f_oneway
f, p = f_oneway(group_a, group_b, group_c)

# 유의하면 사후검정 (Tukey HSD)
from statsmodels.stats.multicomp import pairwise_tukeyhsd
import pandas as pd
df = pd.DataFrame({
    'value': list(group_a) + list(group_b) + list(group_c),
    'group': ['A']*len(group_a) + ['B']*len(group_b) + ['C']*len(group_c)
})
print(pairwise_tukeyhsd(df['value'], df['group']))
```

## 5. 비모수 (정규분포 가정 깨질 때)

| 모수 | 비모수 |
|---|---|
| t-test | Mann-Whitney U |
| 짝지은 t-test | Wilcoxon signed-rank |
| ANOVA | Kruskal-Wallis |
| Pearson 상관 | Spearman 상관 |

```python
from scipy.stats import mannwhitneyu
u, p = mannwhitneyu(group_a, group_b, alternative='two-sided')
```

## A·B 테스트 결과 해석 프레임워크

분석 결과 받으면 이 순서로 보고:

```
1) 표본 크기
   - 사전 power calc 와 일치하나
   - SRM (Sample Ratio Mismatch) 체크: 50/50 분할 의도면 chi-square 로 검증

2) Primary 메트릭
   - 차이 (절대 + 상대%)
   - 95% 신뢰구간
   - p-value
   - 효과 크기

3) Guardrail 메트릭 (악화 안 됐는지)
   - 핵심 KPI 외 부정적 영향 안 받는지

4) 세그먼트 분석
   - 전체는 효과 없어도 일부 세그먼트에 효과 있을 수 있음
   - 단, multiple testing 함정 — Bonferroni / Holm 보정

5) 결정
   - "유의 + 효과 크기 + guardrail 통과 + 비용 정당화" 모두 만족 시 ship
```

## 자주 빠지는 함정

### 함정 1: p-hacking
- 데이터 보면서 가설 만들면 위양성 폭증
- 가설은 데이터 보기 전 결정

### 함정 2: Multiple testing
- 10개 메트릭에서 1개가 유의 (p<0.05) → 우연일 확률 매우 높음
- α / 메트릭 수 (Bonferroni) 또는 Holm-Bonferroni 적용

### 함정 3: Peeking (조기 종료)
- A·B 진행 중 매일 결과 보고 유의해지면 종료 → 위양성 폭증
- 사전 정의한 sample size 도달 후만 결정 (또는 sequential testing 방법론)

### 함정 4: 통계적 유의 ≠ 실무적 의미
- n=1,000,000 이면 0.1%p 차이도 유의
- 효과 크기 + ROI 같이 봐야

### 함정 5: 정규성 가정 무시
- 주문 금액·세션 시간 등은 매우 우편향 (long tail)
- 로그 변환 또는 비모수 검정 고려

## 한국어 보고 템플릿

```
A·B 결과 (X 인센티브 정책)

표본: A=10,234명 / B=10,189명 (SRM 통과)
기간: 2025-04-01 ~ 2025-04-21 (3주)

[Primary] 7일 활성률
- A: 42.1% (95% CI 41.0%~43.2%)
- B: 45.8% (95% CI 44.7%~46.9%)
- 차이: +3.7%p (95% CI +2.0%p ~ +5.4%p)
- p < 0.001
- 결론: 통계적으로 유의 + 실무적으로 의미 있는 크기

[Guardrails]
- 주문당 인센티브 비용: A 1,250원 / B 1,580원 (+26%)
- 라이더 만족도: 변화 없음

[결정] 정책 확장 권장. 단 +26% 비용 증가가 활성률 +3.7%p 가치를 정당화하는지 ROI 검토 필요.
```
