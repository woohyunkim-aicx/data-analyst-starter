---
description: 현재 활성화된 data-analyst-starter 디폴트·프로필 보기
---

# /das-status — 현재 상태

## 동작

1. PROFILE.md 가 있으면 Read 하여 사용자 설정 표시
2. 없으면 "/das-init 미실행 — 먼저 실행 권장" 안내
3. CONFLICTS.md 마지막 생성 시각 표시
4. PII 가드 활성 여부 체크 (hooks.json 확인)
5. 한국어로 요약 출력

## Bash

```bash
PR="${CLAUDE_PLUGIN_ROOT}/PROFILE.md"
CF="${CLAUDE_PLUGIN_ROOT}/CONFLICTS.md"
HK="${CLAUDE_PLUGIN_ROOT}/.claude-plugin/hooks.json"

echo "=== data-analyst-starter 상태 ==="
if [[ -f "$PR" ]]; then
  echo "✅ PROFILE.md 존재 ($(stat -f '%Sm' -t '%Y-%m-%d %H:%M' "$PR"))"
else
  echo "⚠️  PROFILE.md 없음 — /das-init 실행 권장"
fi

if [[ -f "$CF" ]]; then
  echo "✅ CONFLICTS.md ($(stat -f '%Sm' -t '%Y-%m-%d %H:%M' "$CF"))"
else
  echo "ℹ️  진단 미실행 — /das-detect 실행 가능"
fi

if [[ -f "$HK" ]]; then
  echo "✅ PII 가드 hooks 등록됨"
else
  echo "❌ hooks.json 없음 — 플러그인 설치 손상"
fi

CWD="${PWD}"
if [[ -f "$CWD/PII_OK.flag" ]]; then
  echo "⚠️  현재 폴더에 PII_OK.flag 존재 — PII 차단이 다운그레이드됨 (세션 종료 시 삭제 권장)"
fi
```

위 출력 + PROFILE.md 내용 요약을 한국어로 표시.
