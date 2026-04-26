---
name: large-data-patterns
description: 대용량 DataFrame 처리 패턴 — chunking, dask, polars, parquet. pandas 메모리 터질 때 의사결정 트리.
---

# Large Data Patterns

라이더 데이터 같이 수억 행 단위. pandas 가 메모리 터질 때 어떻게 다룰지.

## 의사결정 트리

```
파일 크기?
├─ < 1GB → pandas 그대로 OK
├─ 1~10GB
│   ├─ RAM 충분 (>32GB) → pandas + dtype 최적화
│   ├─ RAM 부족 → chunking 또는 polars
│   └─ 반복 분석 → parquet 변환 + polars
└─ > 10GB
    ├─ 단일 머신 분석 → polars (lazy) 또는 dask
    ├─ 분산 환경 → Spark (Zeppelin)
    └─ DW 안에서 처리 → 가급적 SQL로 끝내고 결과만 다운
```

## 1. CSV → Parquet 변환 (먼저 할 것)

```python
import pandas as pd
# 큰 CSV 첫 read 한 번만 (메모리 허락하면)
df = pd.read_csv('rides.csv', parse_dates=['created_at'])
df.to_parquet('rides.parquet', engine='pyarrow', compression='snappy')
# 다음부터는 parquet read — 5-10배 빠르고 작음
```

Parquet 장점:
- 컬럼 단위 저장 → 필요한 컬럼만 read 가능
- 자동 압축
- 타입 보존 (날짜·범주형 등)
- pandas/polars/dask/spark 모두 지원

## 2. dtype 최적화 (pandas 메모리 50% 절감 가능)

```python
df = pd.read_csv('rides.csv',
    dtype={
        'rider_id': 'int32',          # int64 → int32
        'region': 'category',         # object → category
        'order_amount': 'float32',    # float64 → float32
    },
    parse_dates=['created_at']
)
print(df.memory_usage(deep=True).sum() / 1e9, 'GB')
```

특히 **range 작은 정수** 와 **반복되는 문자열**에서 효과 큼.

## 3. Chunking (pandas)

```python
chunks = []
for chunk in pd.read_csv('big.csv', chunksize=100_000):
    # 필터·집계만, 결과만 저장
    filtered = chunk[chunk['region'] == '서울']
    chunks.append(filtered.groupby('hour').size())

result = pd.concat(chunks).groupby(level=0).sum()
```

장점: 메모리 안전. 단점: groupby/join 같이 전역 연산 어려움.

## 4. Polars (pandas 대안 — 5-10배 빠름)

```python
import polars as pl

# Eager (즉시 read)
df = pl.read_parquet('rides.parquet')
result = (df
    .filter(pl.col('region') == '서울')
    .group_by('hour')
    .agg(pl.col('order_amount').mean())
)

# Lazy (실행 plan 최적화 후 한 번에)
result = (pl.scan_parquet('rides.parquet')   # scan = lazy
    .filter(pl.col('region') == '서울')
    .group_by('hour')
    .agg(pl.col('order_amount').mean())
    .collect()                                  # 여기서 실행
)
```

장점:
- 컬럼 단위 처리 → 빠름
- Lazy mode → 자동 최적화 (predicate pushdown 등)
- 멀티스레드 디폴트
- 메모리 효율 좋음

단점:
- API 가 pandas 와 다름 (학습 곡선)
- 일부 라이브러리 호환성 (pandas 만 받는 라이브러리 있음 → `df.to_pandas()`)

## 5. Dask (pandas 같은 API 로 분산)

```python
import dask.dataframe as dd
df = dd.read_parquet('rides_*.parquet')
result = df.groupby('region')['order_amount'].mean().compute()
```

장점:
- pandas API 거의 그대로
- 자동 병렬 + lazy

단점:
- 단순한 작업은 polars 가 더 빠름
- 셔플(groupby/join) 비용 큼 → 데이터 분할 신경 써야

## 6. Out-of-core SQL (DuckDB)

```python
import duckdb
# CSV/parquet 을 SQL로 직접
result = duckdb.sql("""
    SELECT region, hour, AVG(order_amount) AS avg_amount
    FROM 'rides.parquet'
    WHERE region = '서울'
    GROUP BY region, hour
""").df()
```

장점:
- SQL 익숙한 분석가 친화
- pandas 보다 빠름 (큰 데이터)
- 메모리 안 터짐 (out-of-core)

## 7. Spark (Zeppelin) 권장 임계

다음일 때 Spark 로:
- 데이터 > 50GB
- 분산 클러스터 이미 있음
- Hive 테이블에서 직접

작은 데이터에 Spark 쓰면 오히려 느림 (셋업 오버헤드).

## 메모리 관리 체크리스트

```
□ 필요한 컬럼만 read (`usecols=[...]` 또는 SQL SELECT)
□ 필요한 행만 read (`WHERE` 또는 row group filtering)
□ dtype 최적화 (int32, float32, category)
□ 중간 결과 즉시 삭제 (`del intermediate; gc.collect()`)
□ 큰 string 컬럼은 hash 또는 카테고리화
□ pandas 대신 polars/duckdb 검토
□ 정말 필요하면 chunking 또는 dask
```

## 라이더 도메인 권장 흐름

```
1. DW (BQ/Hive) 에서 SQL 로 최대한 집계
   → 다운로드 데이터 < 1GB 가 이상적
2. 1GB ~ 10GB 면 parquet 으로 받고 polars
3. 그 이상이면 분석 자체를 DW 안에서 (Spark 또는 BQ scheduled query)
```

## 함정

- `df.copy()` 의도치 않은 복사 → 메모리 2배
- `for i, row in df.iterrows()` 매우 느림 → vectorize 또는 `apply`
- `pd.concat([...])` 반복 — 미리 list 모았다가 한 번에 concat
- groupby 후 `apply(custom_func)` 느림 → 가급적 builtin agg
- string 컬럼 비교 (`df[df['x']=='value']`) — category 화 추천
