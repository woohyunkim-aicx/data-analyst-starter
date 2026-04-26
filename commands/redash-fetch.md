---
description: Redash query ID/URL → SQL 가져와서 클로드 코드에서 다루기 (수동 붙여넣기)
argument-hint: [redash query URL 또는 ID]
---

# /redash-fetch — Redash 쿼리 가져오기

외부 API 키 사용 X. 사용자가 직접 Redash에서 SQL 복사 → 클로드 코드에 붙여넣기 → 가공·디버깅·최적화.

## 절차

1. 인자가 URL/ID 면 사용자에게 안내:
   - "Redash 화면에서 SQL을 복사해서 답변으로 붙여주세요. 또는 `~/Downloads/query.sql` 같은 경로 알려주시면 read 합니다."
2. SQL 받으면:
   - dialect 추정 (Presto/Trino 가 Redash 기본 다수)
   - PROFILE.md 의 DW 우선순위와 비교 — dialect 다르면 한 줄 안내
   - `/sql-help` 의 디버깅·최적화 흐름으로 분기 가능
3. 결과 SQL 파일은 작업 폴더에 `redash_query_<id>.sql` 로 저장 (사용자가 다음에 참조)

## 안전

- Redash query 안에 PII 컬럼명이 있을 수 있음(예: `phone_number`) — 결과 데이터 다룰 때만 마스킹 신경
- 쿼리 자체는 보통 안전, 하드코딩된 ID(라이더 ID, 휴대폰)가 있으면 hook이 차단
