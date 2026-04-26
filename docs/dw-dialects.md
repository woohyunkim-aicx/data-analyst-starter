# DW Dialect 비교

자주 쓰는 작업을 BigQuery / Presto/Trino / Spark·Hive 에서 어떻게 하는지 한 페이지에 정리.

## 날짜·시간

| 작업 | BigQuery | Presto/Trino | Spark/Hive |
|---|---|---|---|
| 7일 전 | `DATE_SUB(d, INTERVAL 7 DAY)` | `d - INTERVAL '7' DAY` | `date_sub(d, 7)` |
| 차이 (일) | `DATE_DIFF(d2, d1, DAY)` | `date_diff('day', d1, d2)` | `datediff(d2, d1)` |
| 추출 (시) | `EXTRACT(HOUR FROM t)` | `hour(t)` | `hour(t)` |
| 타임존 변환 | `DATETIME(t, 'Asia/Seoul')` | `t AT TIME ZONE 'Asia/Seoul'` | `from_utc_timestamp(t, 'Asia/Seoul')` |
| 현재 시간 | `CURRENT_TIMESTAMP()` | `current_timestamp` | `current_timestamp()` |

## 형변환

| 작업 | BigQuery | Presto/Trino | Spark/Hive |
|---|---|---|---|
| 안전 변환 (실패시 NULL) | `SAFE_CAST(x AS INT64)` | `TRY_CAST(x AS INTEGER)` | `CAST(x AS INT)` (실패시 NULL) |
| 문자열 → 날짜 | `PARSE_DATE('%Y-%m-%d', s)` | `date_parse(s, '%Y-%m-%d')` | `to_date(s, 'yyyy-MM-dd')` |
| 숫자 → 문자 | `CAST(x AS STRING)` | `CAST(x AS VARCHAR)` | `CAST(x AS STRING)` |

## 문자열

| 작업 | BigQuery | Presto/Trino | Spark/Hive |
|---|---|---|---|
| 길이 | `LENGTH(s)` | `length(s)` | `length(s)` |
| 추출 | `SUBSTR(s, 1, 3)` (1-based) | `substr(s, 1, 3)` (1-based) | `substr(s, 1, 3)` (1-based) |
| 분리 | `SPLIT(s, ',')` (배열) | `split(s, ',')` (배열) | `split(s, ',')` (배열) |
| 첫 요소 | `[OFFSET(0)]` | `[1]` (1-based!) | `[0]` (0-based) |
| 정규식 매치 | `REGEXP_CONTAINS(s, p)` | `regexp_like(s, p)` | `s RLIKE p` |
| 정규식 추출 | `REGEXP_EXTRACT(s, p)` | `regexp_extract(s, p, 1)` | `regexp_extract(s, p, 1)` |
| 대체 | `REPLACE(s, a, b)` | `replace(s, a, b)` | `regexp_replace(s, a, b)` |

## 배열·구조체

| 작업 | BigQuery | Presto/Trino | Spark/Hive |
|---|---|---|---|
| 펼치기 | `, UNNEST(arr) AS item` | `, UNNEST(arr) AS t(item)` | `LATERAL VIEW EXPLODE(arr) t AS item` |
| 길이 | `ARRAY_LENGTH(arr)` | `cardinality(arr)` | `size(arr)` |
| 집계 | `ARRAY_AGG(x)` | `array_agg(x)` | `collect_list(x)` |
| 중복 제거 집계 | `ARRAY_AGG(DISTINCT x)` | `array_agg(DISTINCT x)` | `collect_set(x)` |

## 윈도우 함수 (3개 모두 동일 문법)

```sql
ROW_NUMBER() OVER (PARTITION BY region ORDER BY ts DESC) AS rn
LAG(value, 1) OVER (PARTITION BY rider_id ORDER BY date) AS prev_value
SUM(amount) OVER (PARTITION BY region ORDER BY date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS rolling_7d
```

## 근사 함수

| 작업 | BigQuery | Presto/Trino | Spark/Hive |
|---|---|---|---|
| 근사 카운트 | `APPROX_COUNT_DISTINCT(x)` | `approx_distinct(x)` | `approx_count_distinct(x)` |
| 근사 분위수 | `APPROX_QUANTILES(x, 100)[OFFSET(50)]` | `approx_percentile(x, 0.5)` | `percentile_approx(x, 0.5)` |
| 근사 top N | `APPROX_TOP_COUNT(x, 10)` | `approx_set(x)` 등 (다름) | (직접 구현 필요) |

## 비용·성능 인식

| 항목 | BigQuery | Presto/Trino | Spark/Hive |
|---|---|---|---|
| 과금 단위 | 스캔 바이트 | (자체 인프라) | (자체 클러스터) |
| Dry-run | `bq query --dry_run` | `EXPLAIN` | `EXPLAIN` |
| 파티션 | `WHERE _PARTITIONDATE` | `WHERE part_col` | `WHERE part_col` |
| 클러스터링 | 자동 + 컬럼 지정 | (없음, 정렬키만) | (bucket) |
| Broadcast join | 자동 | 힌트 (`/*+ BROADCAST */`) | 힌트 (`/*+ BROADCAST */`) |

## 디폴트 dialect 고르는 법

PROFILE.md 의 DW 1순위 따름. 우선순위 미지정 시 SQL 내용으로 추정:
- `_PARTITIONDATE`, `SAFE_CAST` → BQ
- `regexp_like`, `TRY_CAST`, `1-based 배열` → Presto
- `LATERAL VIEW EXPLODE`, `RLIKE` → Spark/Hive
