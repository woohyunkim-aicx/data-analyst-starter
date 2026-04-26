---
name: redash-zeppelin-bridge
description: Redash 쿼리·Zeppelin 노트를 클로드 코드에서 다루기 위한 import/export 패턴.
---

# Redash & Zeppelin Bridge

두 도구 모두 웹 UI라 클로드 코드 외부. 쿼리/노트를 끌어와 작업하는 패턴.

## Redash → 클로드 코드

### 방법 A: 수동 복사
1. Redash 화면에서 SQL 영역 전체 복사
2. 클로드 코드에서 `/redash-fetch` 입력 → 답변으로 SQL 붙여넣기

### 방법 B: Redash API (사용자 직접)
```bash
# Redash 사용자가 본인 API key 로 직접 호출 (외부 전송 hook 통과)
curl -H "Authorization: Key YOUR_KEY" \
  "https://redash.example.com/api/queries/123" | jq -r .query > redash_q123.sql
```
이후 `/sql-help redash_q123.sql`

### Redash 결과 다운로드 (CSV)
- Redash → "Download as CSV" → `~/Downloads/result_xxx.csv`
- `/eda ~/Downloads/result_xxx.csv` 로 EDA 시작
- **PII 주의**: Redash 결과는 마스킹 안 됨 → `/pii-scan` 권장

## Zeppelin → 클로드 코드

### 방법: 노트 export
1. Zeppelin 노트 우상단 메뉴 → "Export this note"
2. `.json` 파일 다운로드
3. `/zeppelin-import <파일경로>` 실행 → 셀별로 `.py` / `.sql` 분리

### 분리 디렉토리 구조 (예시)
```
zeppelin_my_analysis/
├── INDEX.md              # 셀 순서·인터프리터·요약
├── note_001_pyspark.py
├── note_002_sparksql.sql
├── note_003_pyspark.py
└── note_004_md.txt        # %md 셀은 텍스트로
```

## 클로드 코드 → Redash/Zeppelin

**자동 push 안 함.** 사용자가 직접 복사해서 웹 UI에 붙여넣기.

작업 결과 SQL/Python 을 사용자가 다음 단계로:
- Redash: SQL 복사 → Redash UI 새 쿼리 생성
- Zeppelin: 셀별 코드 복사 → Zeppelin 노트 새 셀

이렇게 분리해두면:
- 보안 (외부 API 키 클로드 코드에 등록 X)
- 사용자가 항상 마지막 검토 (자율성 = 보수적)

## 자주 막히는 곳

- Redash 결과의 컬럼 이름이 한글 (예: `라이더_수`) — pandas 에서 `df['라이더_수']` OK 지만 SQL 식별자로는 backtick 필요
- Zeppelin export `.json` 파일이 매우 큼 (셀 결과 포함) — 결과 셀은 import 시 무시
- Zeppelin `%spark.sql` 셀의 변수 바인딩 (`${var}`) 은 import 후 수동으로 풀어야 함
