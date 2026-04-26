---
description: Zeppelin 노트 export(.json) → .py / .sql 분리해서 클로드 코드에서 다루기
argument-hint: [.json 파일 경로]
---

# /zeppelin-import — Zeppelin 노트 가져오기

Zeppelin은 웹 UI라 클로드 코드 외부. 분석가가 export한 `.json` 노트북을 받아 셀별로 분리.

## 절차

1. `.json` 파일 read (큰 파일이면 셀 메타만 추출)
2. 셀 인터프리터별로 분리:
   - `%pyspark`, `%python` → `note_001_pyspark.py` (셀 번호 패딩)
   - `%spark`, `%spark.sql` → `note_002_sparksql.sql`
   - `%hive`, `%jdbc` → `note_003_hive.sql`
   - `%md` → 주석으로 변환 후 인접 코드 셀 상단에 첨부
3. 분리된 파일들을 작업 폴더의 `zeppelin_<원본파일명>/` 디렉토리에 저장
4. 인덱스 파일 `INDEX.md` 도 같이 — 셀 순서·인터프리터·첫 줄 요약

## 주의

- Zeppelin은 셀 결과(output)도 .json에 들어있음 — **결과 데이터에 PII 있을 수 있음**, pii-sentinel 에이전트로 빠르게 검사
- 결과는 import 안 함 (코드만), 결과는 원본 .json에 남겨둠
- 사용자에게 "이제 `note_001_pyspark.py` 를 클로드 코드에서 SQL 도우미·EDA 로 다룰 수 있어요" 안내
