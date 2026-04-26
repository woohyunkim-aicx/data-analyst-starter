---
description: 데이터 분석가용 클로드 코드 세팅 — 환경 진단 + 2차 인터뷰 + additive 적용 (메인 진입점)
---

# /das-init — 환경 진단 + 2차 인터뷰 + 적용

이 명령은 **3단계**로 사용자 환경을 분석하고, 답변을 받아 플러그인 내부에만 세팅을 추가합니다. 외부 파일을 절대 수정하지 않습니다 (마지막 옵션 1개 제외 — 사용자가 명시적으로 Yes할 때만).

## 동작 흐름 (반드시 이 순서로)

### Step 1 — 환경 진단 (read-only)

다음 Bash 실행:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/lib/detect.sh"
```

생성되는 파일:
- `${CLAUDE_PLUGIN_ROOT}/CONFLICTS.md` — 이름 충돌 + 역할 중복 + hook 상호작용 매트릭스
- `${CLAUDE_PLUGIN_ROOT}/IMPROVEMENT-PROPOSAL.md` — 자동 적용 X, 참고용 제안

진단 끝나면 **두 파일 내용을 Read**하고, **사용자에게 한국어로 요약** (5-10줄):
- 발견된 충돌 개수, 그리고 어떻게 격리되어 있는지
- 글로벌 CLAUDE.md 라인 수 + 이미 활용 중인 import 패턴
- 설치된 다른 플러그인 개수
- IMPROVEMENT-PROPOSAL에 들어간 항목 (있을 시만)

### Step 2 — 2차 인터뷰 (AskUserQuestion 사용)

`${CLAUDE_PLUGIN_ROOT}/lib/interview.json` 의 질문 7개를 **묶어서** 물어봅니다:

- **첫 번째 묶음 (4개)**: dw_priority, bi_tool, output_channel, pii_strength
- **두 번째 묶음 (3개)**: domain_metrics (freeform — 별도 안내), rider_id_pattern (freeform — 별도 안내), global_import

freeform 항목은 AskUserQuestion에 안 맞으므로, **자유 텍스트 질문으로 별도** 진행:
- "회사 핵심 메트릭 정의를 1-2개라도 입력해주세요. 예: '활성 라이더 = 최근 7일 내 1건 이상 배달 완료'. 모르면 'skip'."
- "라이더 ID 패턴이 있나요? 예: 'R-' 시작. 없으면 'skip'."

global_import는 마지막에 **별도로** AskUserQuestion 1개로 묻기 (디폴트 No).

### Step 3 — Additive 적용

답변을 임시 JSON 파일로 묶어서 `apply-config.sh` 실행:

```bash
TMPFILE=$(mktemp)
cat > "$TMPFILE" <<JSON
{
  "dw_priority": "<answer>",
  "bi_tool": "<answer>",
  "output_channel": "<answer>",
  "pii_strength": "<answer>",
  "domain_metrics": "<answer or skip>",
  "rider_id_pattern": "<answer or skip>",
  "global_import": "<yes or no>"
}
JSON
bash "${CLAUDE_PLUGIN_ROOT}/lib/apply-config.sh" "$TMPFILE"
rm "$TMPFILE"
```

생성/업데이트되는 파일:
- `${CLAUDE_PLUGIN_ROOT}/PROFILE.md` (새로)
- `${CLAUDE_PLUGIN_ROOT}/skills/delivery-domain-glossary/SKILL.md` (메트릭 섹션 채움)
- (사용자가 yes일 때만) `~/.claude/CLAUDE.md` 에 한 줄 import 추가

### Step 4 — 마무리

사용자에게 한국어로 요약:
- 어떤 파일이 만들어졌는지
- 다음에 시도해볼 슬래시 커맨드 3개 추천 (`/sql-help`, `/analysis-brief`, `/eda`)
- PII 가드 동작 테스트 방법: "프롬프트에 가짜 휴대폰 `010-1234-5678` 넣어보면 차단됩니다"
- uninstall 방법: `/das-uninstall`

## 주의사항 (항상 지켜야 함)

1. **글로벌 파일은 절대 자동 수정 X** — global_import == "yes" 일 때만 `~/.claude/CLAUDE.md` 에 한 줄 추가, 그것도 사용자가 명시적으로 Yes 선택 후만
2. **detect.sh는 read-only** — find/ls/grep만 사용, 어떤 파일도 변경 안 함
3. **IMPROVEMENT-PROPOSAL은 자동 적용 안 함** — 출력만, 사용자가 직접 결정
4. **인터뷰 답변은 항상 PROFILE.md로 저장** — 다음 세션에 슬래시 커맨드들이 참조

## 실행 시작

위 단계를 순서대로 진행합니다.
