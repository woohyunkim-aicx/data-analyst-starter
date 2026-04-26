---
description: 파일/CSV/SQL 결과 PII 스캔 — 수동 검사용
argument-hint: [파일 경로 또는 디렉토리]
---

# /pii-scan — PII 수동 스캔

훅이 막을 수 없는 케이스(이미 디스크에 있는 파일, 외부에서 받은 데이터)를 사용자가 명시적으로 검사할 때.

## 절차

1. 인자 받기 — 파일 또는 디렉토리
2. 파일이면: `pii-sentinel` 에이전트로 첫 100KB 검사
3. 디렉토리면: 확장자 `.csv .sql .py .ipynb .txt .json` 만 대상, 파일별로 검사
4. 결과 표 출력:
   - 파일명 | 패턴 | 매치 수 | 권장 조치
5. PII 발견 시 한국어 마스킹 코드 스니펫 제공 (pandas 기준)

## 출력 예

| 파일 | 휴대폰 | 이메일 | 주민번호 | 권장 |
|---|---|---|---|---|
| rides_april.csv | 2,103건 | 0 | 0 | hash 또는 마스킹 |
| analysis.ipynb | 0 | 5 | 0 | 셀 1, 7 점검 |

## 마스킹 코드 (pandas)

```python
import re, hashlib
def mask_phone(s):
    return re.sub(r'(\d{3})\d{4}(\d{4})', r'\1XXXX\2', str(s))
def hash_id(s, salt='your_salt'):
    return hashlib.sha256((salt + str(s)).encode()).hexdigest()[:16]

df['phone'] = df['phone'].apply(mask_phone)
df['rider_id'] = df['rider_id'].apply(hash_id)
```
