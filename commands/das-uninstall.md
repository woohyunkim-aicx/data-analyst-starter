---
description: data-analyst-starter 깔끔히 제거. 글로벌 import 한 줄도 자동 정리.
---

# /das-uninstall — 깔끔한 제거

## 동작 순서

### 1. 글로벌 CLAUDE.md import 라인 정리

다음 Bash로 import 한 줄 + 위 마커 주석을 함께 제거:

```bash
GLOBAL_MD="$HOME/.claude/CLAUDE.md"
if [[ -f "$GLOBAL_MD" ]] && grep -qF "data-analyst-starter/PROFILE.md" "$GLOBAL_MD"; then
  # 마커 주석 + 다음 줄 (import) 함께 제거
  python3 - <<'PY'
import re, os
p = os.path.expanduser("~/.claude/CLAUDE.md")
with open(p) as f: src = f.read()
new = re.sub(
    r'\n*<!-- data-analyst-starter import.*?-->\n@~/\.claude/plugins/data-analyst-starter/PROFILE\.md\n?',
    '\n',
    src
)
# 마커 없이 import만 있는 경우도 제거
new = re.sub(r'\n@~/\.claude/plugins/data-analyst-starter/PROFILE\.md\n', '\n', new)
with open(p, 'w') as f: f.write(new)
print("✅ 글로벌 import 라인 제거됨")
PY
else
  echo "ℹ️ 글로벌 CLAUDE.md 에 추가된 import 없음 — 정리 불필요"
fi
```

### 2. 사용자 컴펌 후 플러그인 디렉토리 삭제

**바로 삭제하지 말고**, 사용자에게 한국어로 컴펌 받은 후 진행:

> "플러그인 디렉토리 `~/.claude/plugins/data-analyst-starter/` 를 완전히 삭제할까요? (PROFILE.md, CONFLICTS.md 등 모든 분석 결과도 함께 사라집니다)"

Yes일 때만:
```bash
rm -rf ~/.claude/plugins/data-analyst-starter/
```

No일 때는 디렉토리만 두고, "수동 삭제: `rm -rf ~/.claude/plugins/data-analyst-starter/`" 안내.

### 3. 마무리 메시지

- 글로벌 CLAUDE.md 변경사항 (있었다면)
- 플러그인 디렉토리 정리 결과
- 클로드 코드 재시작 권장 ("`/plugin reload` 또는 클로드 코드 재시작 시 슬래시 커맨드가 사라집니다")

## 주의

- **PII_OK.flag 파일이 작업 폴더들에 남아있을 수 있음** — 보안상 이것도 함께 정리할지 사용자에게 안내
- settings.json / settings.local.json 은 우리가 건드린 적 없으므로 손대지 않음
