#!/usr/bin/env bash
# PreToolUse:Write|Edit 훅: 새로 쓰는 파일 내용에 PII가 있으면 차단
# Input(stdin): JSON {session_id, cwd, tool_name, tool_input: {file_path, content/old_string/new_string}}
# Output: exit 2 = 차단, exit 0 = 통과
set -uo pipefail

INPUT=$(cat)

# Tool 이름
TOOL=$(printf '%s' "$INPUT" | sed -n 's/.*"tool_name":[[:space:]]*"\([^"]*\)".*/\1/p')

# 검사할 텍스트 추출 (Write: content, Edit: new_string)
TEXT=$(printf '%s' "$INPUT" | python3 -c '
import sys, json
try:
    data = json.load(sys.stdin)
    ti = data.get("tool_input", {})
    parts = []
    for k in ("content", "new_string"):
        v = ti.get(k)
        if isinstance(v, str):
            parts.append(v)
    print("\n".join(parts))
except Exception:
    pass
' 2>/dev/null)

CWD=$(printf '%s' "$INPUT" | sed -n 's/.*"cwd":[[:space:]]*"\([^"]*\)".*/\1/p')
FILE_PATH=$(printf '%s' "$INPUT" | python3 -c '
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get("tool_input", {}).get("file_path", ""))
except Exception:
    pass
' 2>/dev/null)

if [[ -z "$TEXT" ]]; then
  exit 0
fi

# Bypass check
if [[ -n "$CWD" && -f "$CWD/PII_OK.flag" ]]; then
  BYPASS=1
else
  BYPASS=0
fi

declare -a HITS=()
if echo "$TEXT" | grep -qE '[0-9]{6}-?[1-4][0-9]{6}'; then HITS+=("주민등록번호"); fi
if echo "$TEXT" | grep -qE '[0-9]{6}-?[5-8][0-9]{6}'; then HITS+=("외국인등록번호"); fi
if echo "$TEXT" | grep -qE '01[016-9][[:space:]-]?[0-9]{3,4}[[:space:]-]?[0-9]{4}'; then HITS+=("휴대폰번호"); fi
if echo "$TEXT" | grep -qE '([0-9]{4}[[:space:]-]?){3}[0-9]{4}'; then HITS+=("신용카드번호"); fi

if [[ ${#HITS[@]} -eq 0 ]]; then
  exit 0
fi

HITLIST=$(IFS=', '; echo "${HITS[*]}")

if [[ $BYPASS -eq 1 ]]; then
  cat <<EOF
[data-analyst-starter] ⚠️ 파일 쓰기에 PII 감지: $HITLIST (PII_OK.flag로 통과)
대상: $FILE_PATH
EOF
  exit 0
fi

cat <<EOF >&2
[data-analyst-starter] 🛑 $TOOL 차단: 파일에 PII 패턴 감지
대상: $FILE_PATH
감지: $HITLIST

해결:
1) 마스킹 처리 후 다시 시도
2) 일시 우회: 작업 폴더에 'PII_OK.flag' 생성 (세션 종료 시 삭제)
EOF
exit 2
