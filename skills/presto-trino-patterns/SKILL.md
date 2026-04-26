---
name: presto-trino-patterns
description: Presto/Trino/Athena SQL 패턴 — 함수 차이, 타임존, JSON, 윈도우. Redash 디폴트 dialect.
---

# Presto / Trino / Athena Patterns

## 핵심 함수 차이 (BigQuery 와 비교)

| 작업 | Presto/Trino | BQ 대응 |
|---|---|---|
| 날짜 빼기 | `date - INTERVAL '7' DAY` | `DATE_SUB(date, INTERVAL 7 DAY)` |
| 형변환 | `TRY_CAST(x AS INTEGER)` | `SAFE_CAST(x AS INT64)` |
| 정규식 | `regexp_like(s, 'pat')` | `REGEXP_CONTAINS(s, 'pat')` |
| 근사 카운트 | `approx_distinct(x)` | `APPROX_COUNT_DISTINCT(x)` |
| 근사 분위수 | `approx_percentile(x, 0.5)` | `APPROX_QUANTILES(x, 100)[OFFSET(50)]` |
| 문자열 분리 | `split(s, ',')[1]` (1-based) | `SPLIT(s, ',')[OFFSET(0)]` (0-based) |

## 타임존

```sql
-- UTC → KST
SELECT timestamp AT TIME ZONE 'Asia/Seoul' AS kst_time
FROM events;

-- 날짜만
SELECT DATE(timestamp AT TIME ZONE 'Asia/Seoul') AS kst_date
FROM events;
```

## JSON

```sql
-- 키 추출
SELECT json_extract_scalar(payload, '$.rider_id') AS rider_id
FROM events;

-- 배열 펼치기
SELECT t.user_id, item
FROM users CROSS JOIN UNNEST(json_array(payload, '$.items')) AS t(item);
```

## 윈도우 (BQ와 동일 문법)

```sql
SELECT
  region, date, active_riders,
  AVG(active_riders) OVER (
    PARTITION BY region
    ORDER BY date
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) AS rolling_7d
FROM hourly_rider_counts;
```

## Athena 특이점

- 파티션이 외부 (S3 prefix). `MSCK REPAIR TABLE` 로 새 파티션 인식
- `WHERE year='2025' AND month='04'` 같이 string 비교 — 캐스트 주의
- 비용은 스캔 바이트 기준, `LIMIT` 은 비용 절감 안 됨 → 파티션 쓰기
- `WITH (format='PARQUET')` CTAS 로 결과 저장하면 다음 쿼리 가속
