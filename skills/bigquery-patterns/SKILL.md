---
name: bigquery-patterns
description: BigQuery Standard SQL 패턴 — 파티션·클러스터링·ARRAY/STRUCT·비용 추정·근사 함수. 한국 분석가 자주 쓰는 패턴 모음.
---

# BigQuery Patterns

## 비용을 부과하지 않는 디폴트

- `SELECT *` 금지 — 필요한 컬럼만
- 파티션 컬럼 `WHERE` 필수 (보통 `_PARTITIONDATE` 또는 `event_date`)
- 미파티션 테이블이면 LIMIT 으로 우선 탐색
- Dry-run 으로 비용 미리 확인:
  ```bash
  bq query --use_legacy_sql=false --dry_run "SELECT ..."
  ```

## 파티션 + 클러스터 활용

```sql
-- ❌ 풀스캔
SELECT region, COUNT(*) FROM `proj.ds.rides` GROUP BY region;

-- ✅ 파티션 + 클러스터 활용
SELECT region, COUNT(*)
FROM `proj.ds.rides`
WHERE _PARTITIONDATE BETWEEN '2025-04-01' AND '2025-04-30'
  AND region IN ('서울', '부산')  -- 클러스터 컬럼이면 가속
GROUP BY region;
```

## 윈도우 함수 (시간×지역)

```sql
SELECT
  region,
  hour,
  date,
  active_riders,
  AVG(active_riders) OVER (
    PARTITION BY region, hour
    ORDER BY date
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ) AS rolling_7d_avg
FROM hourly_rider_counts;
```

## ARRAY / STRUCT

```sql
-- 배열 펼치기
SELECT user_id, item
FROM users, UNNEST(favorite_items) AS item;

-- 배열 집계
SELECT
  region,
  ARRAY_AGG(STRUCT(rider_id, total_rides) ORDER BY total_rides DESC LIMIT 10) AS top_10
FROM rider_summary
GROUP BY region;
```

## 근사 함수 (큰 카디널리티)

| 정확 | 근사 | 비용 절감 |
|---|---|---|
| `COUNT(DISTINCT x)` | `APPROX_COUNT_DISTINCT(x)` | 큼 |
| `PERCENTILE_CONT` | `APPROX_QUANTILES(x, 100)[OFFSET(50)]` | 큼 |
| `ARRAY_AGG` 후 정렬 | `APPROX_TOP_COUNT(x, 10)` | 큼 |

## SAFE 변형

null/오류 안전:
- `SAFE_CAST(x AS INT64)` — 실패 시 NULL
- `SAFE_DIVIDE(a, b)` — b=0 시 NULL
- `SAFE.PARSE_DATE(...)` — 형식 오류 시 NULL

## 자주 막히는 곳

- **타임존**: BQ 디폴트 UTC. KST 보려면 `DATETIME(timestamp, 'Asia/Seoul')`
- **`STRING` vs `BYTES`**: 한글 길이 측정 시 `LENGTH` 는 문자 수, `BYTE_LENGTH` 는 바이트 수
- **CTE 재계산**: BQ 는 CTE 를 매번 재실행 — 비용 큰 CTE 는 임시 테이블로
