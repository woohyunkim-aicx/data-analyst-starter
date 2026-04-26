---
name: pii-masking-rules
description: 한국 PII 패턴 + 마스킹 코드 (SQL/pandas/Python) 레시피. 회사 외부 LLM 정책 준수용.
---

# PII Masking Rules (한국)

## 패턴 정의

| 항목 | 정규식 | 차단 대상 |
|---|---|---|
| 주민등록번호 | `\d{6}-?[1-4]\d{6}` | 항상 |
| 외국인등록번호 | `\d{6}-?[5-8]\d{6}` | 항상 |
| 휴대폰 | `01[016-9]-?\d{3,4}-?\d{4}` | 항상 |
| 신용카드 | `(\d{4}-?){3}\d{4}` | 항상 |
| 이메일 | `[\w.+-]+@[\w-]+\.\w+` | 실제 사용자 |
| 계좌번호 | `\d{3,6}-?\d{2,6}-?\d{6,}` | 컨텍스트 의존 |

## SQL 마스킹

### BigQuery
```sql
-- 휴대폰 마스킹 (앞3 + XXXX + 뒤4)
CONCAT(LEFT(phone, 3), 'XXXX', RIGHT(phone, 4)) AS phone_masked

-- 해시 (라이더 ID)
TO_HEX(SHA256(CONCAT('salt_', CAST(rider_id AS STRING)))) AS rider_id_hash

-- 이메일 도메인만
CONCAT('***@', SPLIT(email, '@')[OFFSET(1)]) AS email_domain
```

### Presto/Trino
```sql
CONCAT(SUBSTR(phone, 1, 3), 'XXXX', SUBSTR(phone, -4, 4)) AS phone_masked
TO_HEX(SHA256(CAST(CONCAT('salt_', CAST(rider_id AS VARCHAR)) AS VARBINARY))) AS rider_id_hash
```

### Spark SQL
```sql
CONCAT(SUBSTR(phone, 1, 3), 'XXXX', SUBSTR(phone, -4, 4)) AS phone_masked
SHA2(CONCAT('salt_', CAST(rider_id AS STRING)), 256) AS rider_id_hash
```

## pandas 마스킹

```python
import pandas as pd
import re
import hashlib

SALT = 'your_internal_salt'  # 환경 변수에서 로드 권장

def mask_phone(s):
    s = str(s)
    return re.sub(r'(\d{3})\d{4}(\d{4})', r'\1XXXX\2', s) if pd.notna(s) else s

def mask_email_to_domain(s):
    if pd.isna(s) or '@' not in str(s): return s
    return '***@' + str(s).split('@', 1)[1]

def hash_id(s):
    if pd.isna(s): return None
    return hashlib.sha256((SALT + str(s)).encode()).hexdigest()[:16]

# 적용
df['phone'] = df['phone'].apply(mask_phone)
df['email'] = df['email'].apply(mask_email_to_domain)
df['rider_id_hash'] = df['rider_id'].apply(hash_id)
df = df.drop(columns=['rider_id', 'real_name'])  # raw 컬럼 제거
```

## 레벨

| 레벨 | 적용 | 사용처 |
|---|---|---|
| 마스킹 | 일부만 가림 | UI 표시, 로그 |
| 해시 | 단방향, salt 필요 | 분석 (동일성만 비교) |
| 토큰화 | 별도 매핑 테이블 | 복원 필요 시 |
| 제거 | 컬럼 자체 삭제 | 분석 무관 컬럼 |

분석 목적에 맞춰 가장 강한 레벨 선택. 의심스러우면 제거.

## 안전 점검

LLM(클로드 코드 포함) 에 데이터 넘기기 전:
1. `/pii-scan <파일>` 으로 자동 검사
2. raw PII 발견 → 마스킹 후 별도 파일로 저장
3. 마스킹 안 한 상태에서 진행해야 한다면 `PII_OK.flag` (세션 한정)
4. 회사 외부 LLM 정책 위반 가능성 — 보안팀 확인
