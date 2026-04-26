#!/usr/bin/env bash
# UserPromptSubmit 훅: 사용자 프롬프트에 한국 PII 패턴이 있으면 차단
# Input(stdin): JSON {session_id, transcript_path, cwd, hook_event_name, prompt}
# Output: stdout 출력은 컨텍스트로 추가됨. exit code 2면 prompt 차단(stderr가 사용자에게 보임)
set -uo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
PATTERNS="$PLUGIN_ROOT/lib/pii-patterns.json"

# Read stdin
INPUT=$(cat)
PROMPT=$(printf '%s' "$INPUT" | sed -n 's/.*"prompt":[[:space:]]*"\(.*\)".*/\1/p' | head -c 100000)
CWD=$(printf '%s' "$INPUT" | sed -n 's/.*"cwd":[[:space:]]*"\([^"]*\)".*/\1/p')

# Bypass check
if [[ -n "$CWD" && -f "$CWD/PII_OK.flag" ]]; then
  BYPASS=1
else
  BYPASS=0
fi

# Strict patterns (블록 대상)
declare -a HITS=()

# 주민등록번호
if echo "$PROMPT" | grep -qE '[0-9]{6}-?[1-4][0-9]{6}'; then
  HITS+=("주민등록번호")
fi
# 외국인등록번호
if echo "$PROMPT" | grep -qE '[0-9]{6}-?[5-8][0-9]{6}'; then
  HITS+=("외국인등록번호")
fi
# 휴대폰
if echo "$PROMPT" | grep -qE '01[016-9][[:space:]-]?[0-9]{3,4}[[:space:]-]?[0-9]{4}'; then
  HITS+=("휴대폰번호")
fi
# 카드번호
if echo "$PROMPT" | grep -qE '([0-9]{4}[[:space:]-]?){3}[0-9]{4}'; then
  HITS+=("신용카드번호")
fi

if [[ ${#HITS[@]} -eq 0 ]]; then
  exit 0
fi

HITLIST=$(IFS=', '; echo "${HITS[*]}")

if [[ $BYPASS -eq 1 ]]; then
  cat <<EOF
[data-analyst-starter] PII 패턴 감지됨: $HITLIST
PII_OK.flag 가 있어 경고로 다운그레이드합니다. 세션 종료 시 flag 파일을 삭제하세요.
EOF
  exit 0
fi

# Block (exit 2)
cat <<EOF >&2
[data-analyst-starter] 🛑 프롬프트에 PII 패턴이 감지되어 차단했습니다.
감지된 항목: $HITLIST

해결 방법:
1) PII를 제거하거나 마스킹 후 다시 입력 (예: '010-1234-5678' → '010-XXXX-XXXX')
2) 의도한 데이터고 일시 우회가 필요하면, 작업 폴더에 빈 파일 'PII_OK.flag' 생성
   (세션 종료 시 반드시 삭제 권장)
3) 회사 외부 LLM 정책상 PII 전송은 금지되어 있습니다.
EOF
exit 2
