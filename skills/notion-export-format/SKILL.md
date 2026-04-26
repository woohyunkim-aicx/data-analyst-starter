---
name: notion-export-format
description: Notion 마크다운 변환 가이드 — 어떤 Markdown 문법이 Notion에서 잘 렌더링되는지.
---

# Notion Markdown Format

Notion 은 Markdown 표준의 일부만 지원. 잘 동작하는 것 / 안 되는 것 명시.

## ✅ 잘 됨 (그대로 사용)

- Heading: `# H1`, `## H2`, `### H3`
- Bold: `**굵게**`
- Italic: `*기울임*`
- Code inline: `` `코드` ``
- Code block (언어 표시): ```` ```sql ... ``` ````
- 표 (마크다운 표): Notion 자동 표로 변환
- 체크박스: `- [ ]` `- [x]`
- 인용: `> 내용`
- 구분선: `---`
- 링크: `[텍스트](url)`

## ⚠️ 부분 동작

- Toggle (`<details>` HTML) — Notion에서 인식 안 됨. 대신 H3 + 본문으로
- 이미지 (`![](url)`) — 외부 URL은 임베드, 로컬 파일은 별도 업로드 필요
- Footnote — 미지원. 본문 inline 으로 변환

## ❌ 안 됨

- HTML 임베드 (대부분)
- 색상 강조 (마크다운 표준에 없음, Notion UI 에서만)
- 박스/콜아웃: `> 💡 팁` 패턴은 Notion 인용으로 변환됨 (콜아웃 아님)

## Notion 특화 권장 패턴

```markdown
## 핵심 결과
> 💡 **TL;DR**: 한 문장 요약

| 지표 | 값 | 비고 |
|---|---|---|
| ... | ... | ... |

### SQL
```sql
-- 한국어 주석 OK
SELECT ...
```

### 다음 액션
- [ ] @누구 — 무엇을, 언제까지
- [ ] ...
```

## 붙여넣기 팁

1. 코드블록 언어 표시가 안 보이면, Notion 코드블록 우상단 언어 드롭다운으로 수동 선택
2. 표가 깨지면 셀 안에 줄바꿈 있는지 확인 (마크다운 표는 줄바꿈 불가, `<br>` 으로 대체)
3. 긴 한국어 헤더는 자동 줄바꿈 — toggle 로 감싸지 말고 H3 로 쪼개기
