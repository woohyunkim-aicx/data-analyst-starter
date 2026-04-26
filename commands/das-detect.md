---
description: 환경만 진단 (인터뷰·적용 없음). CONFLICTS.md + IMPROVEMENT-PROPOSAL.md 출력.
---

# /das-detect — 환경 진단만

`/das-init` 의 Step 1만 따로 실행. 인터뷰·적용 없음.

```bash
bash "${CLAUDE_PLUGIN_ROOT}/lib/detect.sh"
```

실행 후 두 파일을 Read하고 사용자에게 한국어로 요약:
- `${CLAUDE_PLUGIN_ROOT}/CONFLICTS.md`
- `${CLAUDE_PLUGIN_ROOT}/IMPROVEMENT-PROPOSAL.md`

## 언제 쓰나

- 다른 플러그인을 새로 깔았을 때 충돌 다시 확인
- 글로벌 CLAUDE.md 정리한 후 변경사항 체크
- IMPROVEMENT-PROPOSAL 만 다시 받고 싶을 때
