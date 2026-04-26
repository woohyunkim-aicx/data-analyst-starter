---
name: spark-sql-patterns
description: Spark SQL / Hive QL 패턴 — Zeppelin 환경 위주. 파티션·brodcast join·cache·UDF.
---

# Spark SQL / Hive Patterns

Zeppelin 에서 자주 쓰는 SparkSQL/Hive QL.

## 인터프리터 매직

```
%spark.sql        -- Spark SQL
%pyspark          -- PySpark Python
%spark            -- Spark Scala
%hive             -- Hive (구식)
%jdbc             -- JDBC (Presto 등 외부 DB)
%md               -- Markdown
```

## SparkSQL ↔ BigQuery 차이

| 작업 | Spark SQL | BQ |
|---|---|---|
| 날짜 | `date_sub(date, 7)` | `DATE_SUB(date, INTERVAL 7 DAY)` |
| 형변환 | `CAST(x AS INT)` (오류 시 NULL) | `SAFE_CAST` |
| 정규식 | `RLIKE` 또는 `regexp_extract` | `REGEXP_CONTAINS` |
| 배열 펼치기 | `LATERAL VIEW EXPLODE(arr) t AS item` | `UNNEST(arr) AS item` |
| 근사 | `approx_count_distinct(x)` | `APPROX_COUNT_DISTINCT(x)` |

## 파티션 인식

```sql
-- 명시적 파티션 컬럼 사용
SELECT * FROM logs
WHERE ymd = '20250401' AND hour = '13';
```

파티션 컬럼은 디렉토리로 저장됨 (e.g. `/logs/ymd=20250401/hour=13/`). `WHERE` 빠지면 풀스캔.

## Broadcast JOIN (작은 테이블)

```sql
SELECT /*+ BROADCAST(b) */ a.*, b.region_name
FROM big_table a
JOIN small_lookup b ON a.region_id = b.id;
```

작은 테이블(<수백 MB) 은 broadcast 로 셔플 회피 → 5-10배 빨라질 수 있음.

## Cache (Zeppelin 세션 내)

```python
%pyspark
df = spark.sql("SELECT ... FROM big_table WHERE ...")
df.cache()
df.count()  # 트리거
# 이후 동일 쿼리 빠름
```

## UDF (Zeppelin)

```python
%pyspark
from pyspark.sql.functions import udf
from pyspark.sql.types import StringType

@udf(returnType=StringType())
def mask_phone(p):
    if p is None or len(p) < 11: return p
    return p[:3] + 'XXXX' + p[-4:]

df = df.withColumn("phone", mask_phone(df.phone))
```

## 자주 막히는 곳

- **Shuffle 폭발**: GROUP BY 가 큰 카디널리티 컬럼 → 파티션 수 조정 (`spark.sql.shuffle.partitions`)
- **Skew**: 한 키에 데이터 몰림 → salting 또는 broadcast 변경
- **Hive/Spark 함수 차이**: 같은 이름이라도 동작 미묘하게 다름 — `spark.sql.dialect` 확인
