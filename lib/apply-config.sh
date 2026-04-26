#!/usr/bin/env bash
# 사용자 답변(JSON) → PROFILE.md 작성 + delivery-domain-glossary 채움
# Usage: ./apply-config.sh <answers.json>
# answers.json 예시:
# {
#   "dw_priority": "bigquery",
#   "bi_tool": "redash",
#   "output_channel": "notion",
#   "pii_strength": "strict",
#   "domain_metrics": "활성 라이더 = ...",
#   "rider_id_pattern": "R-",
#   "global_import": "no"
# }
set -uo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
ANSWERS_FILE="${1:-}"

if [[ -z "$ANSWERS_FILE" || ! -f "$ANSWERS_FILE" ]]; then
  echo "Usage: $0 <answers.json>" >&2
  exit 1
fi

PROFILE="$PLUGIN_ROOT/PROFILE.md"
GLOSSARY="$PLUGIN_ROOT/skills/delivery-domain-glossary/SKILL.md"

# JSON 파싱 (python3)
parse() {
  python3 -c "
import sys, json
with open('$ANSWERS_FILE') as f:
    d = json.load(f)
print(d.get('$1', ''))
"
}

DW=$(parse dw_priority)
BI=$(parse bi_tool)
OUT_CHAN=$(parse output_channel)
PII=$(parse pii_strength)
METRICS=$(parse domain_metrics)
RIDER_PATTERN=$(parse rider_id_pattern)
GLOBAL_IMPORT=$(parse global_import)

# PROFILE.md 작성 (runtime/* + memory/MEMORY.md import 포함)
cat > "$PROFILE" <<EOF
# PROFILE.md — data-analyst-starter 사용자 프로필

생성 시각: $(date '+%Y-%m-%d %H:%M:%S')

이 파일은 \`/das-init\` 의 답변에서 자동 생성됐습니다.
변경하려면 \`/das-config\` 사용 또는 이 파일을 직접 편집.

## 사용자 컨텍스트

- DW 1순위: **$DW**
- BI 도구 1순위: **$BI**
- 결과물 메인 채널: **$OUT_CHAN**
- PII 가드 강도: **$PII**

## 응답 디폴트

- 언어: 한국어 메인 + 친절 설명
- 자율성: 실행 전 항상 컴펌 (보수적, 학습 모드)
- 외부 연동: 마크다운/CSV grid only (MCP 토큰 없음)
- 모델 정책: opus (큰 그림·설계) / sonnet (실행) — haiku 미사용 (안정성 우선)

## 도메인 메트릭 사전

$METRICS

## PII 추가 패턴

라이더 ID 패턴: $RIDER_PATTERN

---

## 운영 정책 (모든 분석가 공통)

@~/.claude/plugins/data-analyst-starter/runtime/RULES.md
@~/.claude/plugins/data-analyst-starter/runtime/TRIGGERS.md
@~/.claude/plugins/data-analyst-starter/runtime/PIPELINES.md
@~/.claude/plugins/data-analyst-starter/runtime/CODING-STANDARDS.md
@~/.claude/plugins/data-analyst-starter/runtime/SKILL-PRIORITY.md

## 메모리 인덱스 (분석가별)

@~/.claude/plugins/data-analyst-starter/memory/MEMORY.md

---

## LLM 사용 가이드 (Claude Code 본인용)

위 사용자 컨텍스트 + 운영 정책을 따라 다음 디폴트로 동작:

1. SQL 작성 시 dialect는 **$DW** 우선 (요청 없으면 BQ도 후보로 제시)
2. 분석 결과 문서화는 **$OUT_CHAN** 포맷에 맞춰 마크다운 출력
3. 코드 설명은 한국어로 친절히, 신입 분석가 기준
4. PII 패턴 발견 시 강도 **$PII** 적용 (hook이 1차 차단, 본인은 2차 가드)
5. 도메인 메트릭 정의를 따름. 정의되지 않은 메트릭이면 사용자에게 정의를 물어볼 것 (잘못된 추측 금지)
6. RULES.md 의 R1-R10 영구 규칙 항상 준수 (특히 R1 타임존, R2 분모0, R3 p-hacking, R7 PII)
7. TRIGGERS.md 의 자동 트리거 매트릭스 따라 적절한 명령·스킬·에이전트 제안
8. SKILL-PRIORITY.md 따라 process(metric-agreement, analysis-brief) → implementation(SQL/EDA) → output(notion/slack) 순서

EOF

# delivery-domain-glossary SKILL.md 업데이트 (메트릭 섹션만)
if [[ -f "$GLOSSARY" ]]; then
  # 기존 파일에 사용자 정의가 있다면 append, 없다면 마커 자리에 작성
  if [[ -n "$METRICS" && "$METRICS" != "skip" ]]; then
    if grep -q '<!-- USER_METRICS_START -->' "$GLOSSARY"; then
      python3 <<PY
import re
path = "$GLOSSARY"
with open(path) as f: src = f.read()
new = re.sub(
    r'<!-- USER_METRICS_START -->.*?<!-- USER_METRICS_END -->',
    '<!-- USER_METRICS_START -->\n$METRICS\n<!-- USER_METRICS_END -->',
    src, flags=re.S
)
with open(path, 'w') as f: f.write(new)
PY
    fi
  fi
fi

# Global import (사용자가 yes 선택 시만)
if [[ "$GLOBAL_IMPORT" == "yes" ]]; then
  GLOBAL_MD="$HOME/.claude/CLAUDE.md"
  IMPORT_LINE="@~/.claude/plugins/data-analyst-starter/PROFILE.md"
  if [[ -f "$GLOBAL_MD" ]]; then
    if ! grep -qF "$IMPORT_LINE" "$GLOBAL_MD"; then
      echo "" >> "$GLOBAL_MD"
      echo "<!-- data-analyst-starter import (uninstall 시 이 줄도 함께 삭제) -->" >> "$GLOBAL_MD"
      echo "$IMPORT_LINE" >> "$GLOBAL_MD"
      echo "[apply-config] Global CLAUDE.md 에 import 한 줄 추가됨"
    else
      echo "[apply-config] import 이미 존재 — 스킵"
    fi
  fi
else
  echo "[apply-config] Global CLAUDE.md 미수정 (사용자 선택)"
fi

echo "[apply-config] 완료: PROFILE.md 작성됨"
echo "  $PROFILE"
