#!/usr/bin/env bash
# PreToolUse:Bash 훅: 외부로 데이터를 전송할 가능성이 있는 명령에 대해 PII 첨부 여부 검사
# 차단 대상: curl, wget, gh (gist/issue/PR 본문), aws s3 cp, gcloud storage cp, scp, rsync
# Input(stdin): JSON {tool_input: {command}}
set -uo pipefail

INPUT=$(cat)
CMD=$(printf '%s' "$INPUT" | python3 -c '
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get("tool_input", {}).get("command", ""))
except Exception:
    pass
' 2>/dev/null)
CWD=$(printf '%s' "$INPUT" | sed -n 's/.*"cwd":[[:space:]]*"\([^"]*\)".*/\1/p')

if [[ -z "$CMD" ]]; then
  exit 0
fi

# 외부 전송 명령 패턴인지 확인
EXTERNAL_CMD=0
if echo "$CMD" | grep -qE '(^|[[:space:]|;&])(curl|wget|scp|rsync)([[:space:]]|$)'; then
  EXTERNAL_CMD=1
fi
if echo "$CMD" | grep -qE 'gh[[:space:]]+(gist|issue|pr)[[:space:]]+(create|comment|edit)'; then
  EXTERNAL_CMD=1
fi
if echo "$CMD" | grep -qE 'aws[[:space:]]+s3[[:space:]]+cp'; then
  EXTERNAL_CMD=1
fi
if echo "$CMD" | grep -qE 'gcloud[[:space:]]+storage[[:space:]]+cp'; then
  EXTERNAL_CMD=1
fi

if [[ $EXTERNAL_CMD -eq 0 ]]; then
  exit 0
fi

# Bypass check
if [[ -n "$CWD" && -f "$CWD/PII_OK.flag" ]]; then
  BYPASS=1
else
  BYPASS=0
fi

# 명령어 안에 PII 패턴이 직접 들어있는지
declare -a HITS=()
if echo "$CMD" | grep -qE '[0-9]{6}-?[1-4][0-9]{6}'; then HITS+=("주민등록번호"); fi
if echo "$CMD" | grep -qE '01[016-9][[:space:]-]?[0-9]{3,4}[[:space:]-]?[0-9]{4}'; then HITS+=("휴대폰번호"); fi
if echo "$CMD" | grep -qE '([0-9]{4}[[:space:]-]?){3}[0-9]{4}'; then HITS+=("신용카드번호"); fi

# 명령어가 첨부 파일을 참조하는지 (-d @file, --data-binary @file, < file 등)
ATTACHED_FILES=$(echo "$CMD" | grep -oE '@[A-Za-z0-9_./-]+' | sed 's/^@//')
ATTACHED_FILES+=$'\n'$(echo "$CMD" | grep -oE '<[[:space:]]*[A-Za-z0-9_./-]+' | sed 's/^<[[:space:]]*//')

if [[ -n "$ATTACHED_FILES" && -n "$CWD" ]]; then
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    fpath="$f"
    [[ "$f" != /* ]] && fpath="$CWD/$f"
    if [[ -f "$fpath" ]]; then
      sample=$(head -c 100000 "$fpath" 2>/dev/null)
      if echo "$sample" | grep -qE '[0-9]{6}-?[1-4][0-9]{6}'; then HITS+=("$f:주민번호"); fi
      if echo "$sample" | grep -qE '01[016-9][[:space:]-]?[0-9]{3,4}[[:space:]-]?[0-9]{4}'; then HITS+=("$f:휴대폰"); fi
    fi
  done <<< "$ATTACHED_FILES"
fi

if [[ ${#HITS[@]} -eq 0 ]]; then
  # 외부 전송 명령이긴 하지만 PII 미검출 — 단순 안내만 (통과)
  cat <<EOF
[data-analyst-starter] ℹ️ 외부 전송 명령 감지 (PII 미검출). 데이터가 회사 외부로 나가지 않는지 확인하세요.
EOF
  exit 0
fi

HITLIST=$(IFS=', '; echo "${HITS[*]}")

if [[ $BYPASS -eq 1 ]]; then
  cat <<EOF
[data-analyst-starter] ⚠️ Bash 외부 전송 + PII 감지: $HITLIST (PII_OK.flag로 통과)
EOF
  exit 0
fi

cat <<EOF >&2
[data-analyst-starter] 🛑 Bash 차단: 외부 전송 명령에 PII가 포함되어 있습니다.
감지: $HITLIST

해결:
1) 첨부 데이터에서 PII 제거/마스킹 후 재실행
2) 명시적으로 PII 전송이 허용된 작업이면 'PII_OK.flag' 생성
3) 회사 외부 LLM 정책 위반 가능성 — 보안팀 확인 권장
EOF
exit 2
