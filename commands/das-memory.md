---
description: 분석가 메모리 4-type 관리 — list, add, recall (feedback/project/reference)
argument-hint: [list | add <type> | recall <query>]
---

# /das-memory — 메모리 관리

`memory/MEMORY.md` 인덱스 + `memory/{feedback,project,reference}/` 디렉토리 관리.

## 사용법

### `/das-memory list`
- `memory/MEMORY.md` Read → 한국어 요약 출력 (타입별 개수 + 최근 항목)
- 디렉토리 ls → frontmatter description 추출

### `/das-memory add <type>`
- type ∈ {feedback, project, reference}
- 사용자에게 묻기:
  1. 메모리 이름 (slug)
  2. 한 줄 description (회수 시 검색 키)
  3. 본문
- 파일 생성: `memory/<type>/<slug>.md`
- frontmatter: `name`, `description`, `type`, `created`
- MEMORY.md 인덱스 표에 한 줄 추가

### `/das-memory recall <query>`
- MEMORY.md 인덱스에서 description grep
- 매치 파일들 Read
- 한국어로 종합 요약

### `/das-memory remove <type> <slug>`
- 파일 삭제 + MEMORY.md 표에서 줄 제거
- 사용자 컴펌 받은 후 진행

## 절차 디테일 (LLM 가이드)

### add 시 PII 가드
사용자가 입력한 본문에 PII (휴대폰·주민번호 등) 있으면 hook 이 차단. 메모리도 결국 LLM 컨텍스트라 PII 들어가면 안 됨.

### 저장 형식 표준
```markdown
---
name: <slug>
description: <한 줄, 회수 시 검색 키>
type: feedback | project | reference
created: YYYY-MM-DD
---

<본문>
```

### 인덱스 업데이트
add 후 MEMORY.md 의 해당 타입 섹션 표에 한 줄 추가:
```markdown
- [<slug>](<type>/<slug>.md) — <description>
```

기존에 같은 slug 있으면 덮어쓸지 사용자에게 묻기.

### 우선순위
- feedback / project 가 자주 변함 → 매번 신선도 확인
- reference 는 안정적 — 6개월 이상 된 URL 은 검증 후 사용

## 안전

- **메모리에 PII 절대 금지** — hook 이 차단하지만 분석가도 2차 가드
- **회사 기밀 금지** — 메모리도 LLM 컨텍스트
- 메모리 파일 git commit 안 함 (`memory/feedback/*.md` 등은 .gitignore 권장 — 다음 v 에서 처리)
- uninstall 시 `/das-uninstall` 이 메모리 정리 옵션 제공

## 예시

```
/das-memory add feedback
> name: pm-jaehyun-feedback
> description: 재현 PM 이 자주 지적하는 것 — 분모 명시 안 함, 신뢰구간 누락
> body: ...
```

```
/das-memory recall 활성률 분석
→ project/rider-activation-2026-04.md 매치 → 가설·결과 요약
```
