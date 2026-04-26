# Analyst Memory Index

분석가 작업 메모리 인덱스. 4가지 타입을 분류해 저장.

이 파일은 PROFILE.md 가 import 하므로 매 세션 자동 로드됨 (글로벌 import 시).

---

## 메모리 타입

| 타입 | 용도 | 디렉토리 |
|---|---|---|
| **user** | 분석가 본인 컨텍스트 (역할·도구·언어 선호) | PROFILE.md (별도) |
| **feedback** | PM·동료에게 자주 받는 피드백, 분석가가 반복 수정하는 것 | `memory/feedback/` |
| **project** | 진행중·최근 분석 트래킹 (가설·결과·다음 액션) | `memory/project/` |
| **reference** | 회사 wiki·BI 대시보드·메트릭 사전·코드 위치 포인터 | `memory/reference/` |

`user` 메모리는 `PROFILE.md` 한 곳 (interview 결과). 나머지 3가지가 이 디렉토리.

---

## 저장 정책 (Save)

### 언제 저장
- **feedback**: PM/동료가 같은 지적 2회 이상 → 영구 기록
- **project**: 분석 시작 시 1회 작성, 결과·결정 단계마다 업데이트
- **reference**: 새 회사 시스템·wiki 위치 알게 됨 → 즉시

### 저장 형식
각 메모리는 별도 파일. frontmatter:
```markdown
---
name: <slug>
description: <one-line summary for retrieval>
type: feedback | project | reference
created: YYYY-MM-DD
---

<body>
```

### 저장하지 말 것
- 1회성 작업 메모 (그건 그냥 노트북에)
- 회사 보안 정보 (이 메모리도 결국 LLM 컨텍스트로 들어감 — 메모리에 PII·기밀 절대 금지)
- 코드 자체 (그건 git 에)

---

## 회수 정책 (Recall)

### 언제 회수
- "지난번 분석" / "전에 했던" 사용자 신호 → project 검색
- "PM 이 자주 말하는" / "주의할 점" → feedback 검색
- "대시보드 어디" / "wiki" → reference 검색

### 회수 방법
1. `/das-memory recall <query>` 명령
2. MEMORY.md 인덱스 grep
3. 매치 파일 Read

### 회수 시 주의
- 메모리는 시점 정보. 오래된 reference (예: 6개월 전 wiki URL) 는 검증 후 사용
- project 메모리는 빠르게 변함 — 매번 신선도 확인

---

## 인덱스

> 메모리 파일이 추가될 때마다 이 표 수동 업데이트 (`/das-memory add` 가 자동 추가).

### Feedback
(아직 없음. `/das-memory add feedback` 으로 추가)

### Project
(아직 없음)

### Reference
(아직 없음)

---

## 표준 회사 reference 후보 (사용자가 채울 자리)

다음은 분석가가 자주 참조하는 회사 시스템들 — `/das-memory add reference` 로 등록 권장:

- 회사 BI 대시보드 (Tableau/Looker URL)
- Redash 인스턴스 URL
- Zeppelin 인스턴스 URL
- 회사 wiki/Confluence 메인 페이지
- DW 스키마 문서
- 데이터 사전·메트릭 카탈로그
- A/B 테스트 플랫폼
- 데이터 권한 신청 페이지
- 보안·PII 정책 문서

이 항목들을 `/das-memory add reference` 로 한 번 등록해두면 매번 검색 안 해도 됨.
