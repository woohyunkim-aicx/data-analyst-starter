#!/usr/bin/env bash
# 환경 진단 스크립트 (read-only)
# 출력: ~/.claude/plugins/data-analyst-starter/CONFLICTS.md
# 옵션: --quiet (콘솔 출력 최소화), --json (JSON으로만 출력)
set -uo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
OUT="$PLUGIN_ROOT/CONFLICTS.md"
PROPOSAL="$PLUGIN_ROOT/IMPROVEMENT-PROPOSAL.md"

QUIET=0
for arg in "$@"; do
  [[ "$arg" == "--quiet" ]] && QUIET=1
done

log() { [[ $QUIET -eq 0 ]] && echo "$@"; }

log "[detect] ~/.claude 환경을 read-only로 스캔합니다…"

# 1) Global CLAUDE.md
GLOBAL_CLAUDE_MD="$CLAUDE_HOME/CLAUDE.md"
GLOBAL_CLAUDE_LINES=0
GLOBAL_CLAUDE_IMPORTS=""
if [[ -f "$GLOBAL_CLAUDE_MD" ]]; then
  GLOBAL_CLAUDE_LINES=$(wc -l < "$GLOBAL_CLAUDE_MD" | tr -d ' ')
  GLOBAL_CLAUDE_IMPORTS=$(grep -E '^@' "$GLOBAL_CLAUDE_MD" 2>/dev/null | head -20 || true)
fi

# 2) Settings
SETTINGS_FILES=()
for f in "$CLAUDE_HOME/settings.json" "$CLAUDE_HOME/settings.local.json"; do
  [[ -f "$f" ]] && SETTINGS_FILES+=("$f")
done

HOOKS_DETECTED=""
PERMS_DETECTED=""
for f in "${SETTINGS_FILES[@]}"; do
  if grep -q '"hooks"' "$f" 2>/dev/null; then
    HOOKS_DETECTED+="$f, "
  fi
  if grep -q '"permissions"' "$f" 2>/dev/null; then
    PERMS_DETECTED+="$f, "
  fi
done

# 3) Plugins
PLUGINS_DIR="$CLAUDE_HOME/plugins"
INSTALLED_PLUGINS=()
if [[ -d "$PLUGINS_DIR" ]]; then
  while IFS= read -r p; do
    name=$(basename "$p")
    [[ "$name" == "data-analyst-starter" ]] && continue
    [[ -d "$p" ]] && INSTALLED_PLUGINS+=("$name")
  done < <(find "$PLUGINS_DIR" -mindepth 1 -maxdepth 1 -type d 2>/dev/null)
fi

# 4) Agents (글로벌)
GLOBAL_AGENTS=()
if [[ -d "$CLAUDE_HOME/agents" ]]; then
  while IFS= read -r f; do
    name=$(basename "$f" .md)
    GLOBAL_AGENTS+=("$name")
  done < <(find "$CLAUDE_HOME/agents" -maxdepth 1 -name "*.md" -type f 2>/dev/null)
fi

# 5) Skills (글로벌)
GLOBAL_SKILLS=()
if [[ -d "$CLAUDE_HOME/skills" ]]; then
  while IFS= read -r d; do
    name=$(basename "$d")
    GLOBAL_SKILLS+=("$name")
  done < <(find "$CLAUDE_HOME/skills" -mindepth 1 -maxdepth 1 -type d 2>/dev/null)
fi

# 6) Commands (글로벌)
GLOBAL_COMMANDS=()
if [[ -d "$CLAUDE_HOME/commands" ]]; then
  while IFS= read -r f; do
    name=$(basename "$f" .md)
    GLOBAL_COMMANDS+=("$name")
  done < <(find "$CLAUDE_HOME/commands" -maxdepth 1 -name "*.md" -type f 2>/dev/null)
fi

# 7) 충돌 검사: 우리 플러그인이 추가하는 이름과 비교
OUR_COMMANDS=(das-init das-detect das-uninstall das-status das-config das-memory sql-help eda analysis-brief metric-agreement notion-export slack-summary zeppelin-import redash-fetch pii-scan pre-share)
OUR_AGENTS=(sql-mentor data-explainer analysis-planner eda-runner pii-sentinel)
OUR_SKILLS=(bigquery-patterns presto-trino-patterns spark-sql-patterns pandas-eda analyst-frameworks analysis-brief-template notion-export-format slack-summary-format pii-masking-rules delivery-domain-glossary redash-zeppelin-bridge statistical-tests large-data-patterns metric-agreement-template pre-share-checklist)

CMD_CONFLICTS=()
for o in "${OUR_COMMANDS[@]}"; do
  for g in "${GLOBAL_COMMANDS[@]:-}"; do
    [[ "$o" == "$g" ]] && CMD_CONFLICTS+=("$o")
  done
done

AGENT_CONFLICTS=()
for o in "${OUR_AGENTS[@]}"; do
  for g in "${GLOBAL_AGENTS[@]:-}"; do
    [[ "$o" == "$g" ]] && AGENT_CONFLICTS+=("$o")
  done
done

SKILL_CONFLICTS=()
for o in "${OUR_SKILLS[@]}"; do
  for g in "${GLOBAL_SKILLS[@]:-}"; do
    [[ "$o" == "$g" ]] && SKILL_CONFLICTS+=("$o")
  done
done

# 8) 역할 중복 의심 (이름은 다르지만 같은 역할)
ROLE_OVERLAPS=()
for g in "${GLOBAL_AGENTS[@]:-}"; do
  case "$g" in
    sql-pro|sql-*) ROLE_OVERLAPS+=("$g (SQL) ↔ 우리: sql-mentor — 둘 다 활성화 가능, 호출 시 사용자가 선택")
      ;;
    *eda*|*data-scientist*|*data-engineer*) ROLE_OVERLAPS+=("$g ↔ 우리: eda-runner — 역할 일부 겹침")
      ;;
  esac
done

# 9) Hook 충돌 (UserPromptSubmit / PreToolUse 둘 다 등록되면 둘 다 실행됨 → 충돌 아니지만 누적 차단 가능성)
HOOK_NOTE=""
if [[ -n "$HOOKS_DETECTED" ]]; then
  HOOK_NOTE="기존 hooks가 ${HOOKS_DETECTED%, } 에 정의되어 있음. 우리 플러그인 hooks는 plugin-scope로 추가되며, 실행 순서는 settings → plugin 순. PII 차단이 누적 적용되어도 안전하지만 응답이 두 번 차단될 수 있음."
fi

# CONFLICTS.md 작성
cat > "$OUT" <<EOF
# CONFLICTS.md — 환경 진단 리포트

생성 시각: $(date '+%Y-%m-%d %H:%M:%S')
스캔 범위: \`$CLAUDE_HOME\` (read-only)

> 이 파일은 \`/das-detect\` 또는 \`/das-init\` 실행 시 매번 새로 생성됩니다.
> **자동 수정은 일어나지 않습니다.** 모든 결정은 사용자가 합니다.

## 1. 글로벌 CLAUDE.md

- 경로: \`$GLOBAL_CLAUDE_MD\`
- 라인 수: $GLOBAL_CLAUDE_LINES
- import 라인 (상위 20):
\`\`\`
${GLOBAL_CLAUDE_IMPORTS:-(없음)}
\`\`\`

## 2. settings.json / settings.local.json

EOF

if [[ ${#SETTINGS_FILES[@]} -eq 0 ]]; then
  echo "- (없음)" >> "$OUT"
else
  for f in "${SETTINGS_FILES[@]}"; do
    echo "- \`$f\`" >> "$OUT"
  done
  echo "" >> "$OUT"
  echo "**Hooks 정의됨**: ${HOOKS_DETECTED:-없음}" >> "$OUT"
  echo "" >> "$OUT"
  echo "**Permissions 정의됨**: ${PERMS_DETECTED:-없음}" >> "$OUT"
fi

cat >> "$OUT" <<EOF

## 3. 설치된 플러그인 (data-analyst-starter 제외)

EOF
if [[ ${#INSTALLED_PLUGINS[@]} -eq 0 ]]; then
  echo "- (없음)" >> "$OUT"
else
  for p in "${INSTALLED_PLUGINS[@]}"; do
    echo "- \`$p\`" >> "$OUT"
  done
fi

cat >> "$OUT" <<EOF

## 4. 글로벌 agents / skills / commands

- agents (\`$CLAUDE_HOME/agents\`): ${#GLOBAL_AGENTS[@]}개
EOF
for a in "${GLOBAL_AGENTS[@]:-}"; do echo "  - $a" >> "$OUT"; done

cat >> "$OUT" <<EOF
- skills (\`$CLAUDE_HOME/skills\`): ${#GLOBAL_SKILLS[@]}개
EOF
for s in "${GLOBAL_SKILLS[@]:-}"; do echo "  - $s" >> "$OUT"; done

cat >> "$OUT" <<EOF
- commands (\`$CLAUDE_HOME/commands\`): ${#GLOBAL_COMMANDS[@]}개
EOF
for c in "${GLOBAL_COMMANDS[@]:-}"; do echo "  - $c" >> "$OUT"; done

cat >> "$OUT" <<EOF

## 5. 이름 충돌 (data-analyst-starter ↔ 기존)

### Commands
EOF
if [[ ${#CMD_CONFLICTS[@]} -eq 0 ]]; then
  echo "- 충돌 없음 ✅ (모든 명령은 das- 프리픽스 또는 분석가 전용 이름 사용)" >> "$OUT"
else
  for c in "${CMD_CONFLICTS[@]}"; do echo "- ⚠️ \`$c\` — 기존 글로벌 명령과 동일" >> "$OUT"; done
fi

cat >> "$OUT" <<EOF

### Agents
EOF
if [[ ${#AGENT_CONFLICTS[@]} -eq 0 ]]; then
  echo "- 이름 충돌 없음 ✅" >> "$OUT"
else
  for a in "${AGENT_CONFLICTS[@]}"; do echo "- ⚠️ \`$a\` — 기존 글로벌 에이전트와 동일" >> "$OUT"; done
fi

cat >> "$OUT" <<EOF

### Skills
EOF
if [[ ${#SKILL_CONFLICTS[@]} -eq 0 ]]; then
  echo "- 이름 충돌 없음 ✅" >> "$OUT"
else
  for s in "${SKILL_CONFLICTS[@]}"; do echo "- ⚠️ \`$s\` — 기존 글로벌 스킬과 동일" >> "$OUT"; done
fi

cat >> "$OUT" <<EOF

## 6. 역할 중복 의심 (이름은 다르지만 비슷한 일)

EOF
if [[ ${#ROLE_OVERLAPS[@]} -eq 0 ]]; then
  echo "- 명백한 중복 없음" >> "$OUT"
else
  for r in "${ROLE_OVERLAPS[@]}"; do echo "- $r" >> "$OUT"; done
fi

cat >> "$OUT" <<EOF

## 7. Hook 상호작용

$HOOK_NOTE

우리 플러그인 hooks (plugin-scope에서만):
- UserPromptSubmit → pii-prompt-guard.sh
- PreToolUse:Write|Edit → pii-write-guard.sh
- PreToolUse:Bash → pii-bash-guard.sh

## 8. 다음 단계

- 충돌 발견 시: \`/das-init\` 실행하면 항목별로 어떻게 다룰지 물어봅니다 (skip / coexist / 비활성화 제안만).
- 개선 제안은 \`IMPROVEMENT-PROPOSAL.md\` 에 별도 출력 (자동 적용 X).
EOF

# IMPROVEMENT-PROPOSAL.md 작성 (간단한 제안만)
cat > "$PROPOSAL" <<EOF
# IMPROVEMENT-PROPOSAL.md

생성 시각: $(date '+%Y-%m-%d %H:%M:%S')

> 기존 세팅 검토 결과 발견된 개선 가능 항목입니다.
> **이 플러그인은 자동으로 적용하지 않습니다.** 참고용 제안.

EOF

if [[ $GLOBAL_CLAUDE_LINES -gt 500 ]]; then
  cat >> "$PROPOSAL" <<EOF
## 글로벌 CLAUDE.md 길이

- 현재 $GLOBAL_CLAUDE_LINES 라인. 매 프롬프트마다 토큰을 소비합니다.
- 제안: 자주 안 쓰는 섹션을 \`~/.claude/refs/\` 로 옮기고 필요 시 Read하는 패턴 (글로벌 CLAUDE.md에 이미 그런 패턴이 있다면 무시)

EOF
fi

if [[ ${#INSTALLED_PLUGINS[@]} -gt 10 ]]; then
  cat >> "$PROPOSAL" <<EOF
## 설치된 플러그인 다수 (${#INSTALLED_PLUGINS[@]}개)

- 활용도 낮은 플러그인이 있으면 비활성화로 토큰 절약 가능
- 제안: \`/plugin\` 명령으로 활성/비활성 관리

EOF
fi

if [[ -z "$HOOKS_DETECTED" ]]; then
  cat >> "$PROPOSAL" <<EOF
## Hooks 미정의

- 글로벌 settings에 hooks가 없습니다.
- 우리 플러그인의 PII hook이 첫 가드가 됩니다. 잘 동작하는지 \`/pii-scan\` 으로 테스트 권장.

EOF
fi

cat >> "$PROPOSAL" <<EOF
---
이 파일은 참고용입니다. 적용 여부는 사용자가 결정하세요.
EOF

log "[detect] 완료. 결과:"
log "  - $OUT"
log "  - $PROPOSAL"
