---
description: PM·분석가 메트릭 합의 1-pager 작성 — 분석 시작 전 정의 명문화로 사후 논쟁 방지
argument-hint: [메트릭 또는 분석 주제]
---

# /metric-agreement — 메트릭 합의서

`metric-agreement-template` 스킬 사용. 분석 시작 전 PM 과 합의한 정의를 명문화.

## 인자: $ARGUMENTS

빈 인자면 사용자에게 물어보기:
1. 어떤 메트릭(들) ? (예: 활성 라이더율, 매칭률)
2. 누구와 합의? (PM 이름)
3. 분석 목적 1줄

## 절차

1. PROFILE.md 의 도메인 메트릭 사전 확인
2. 사용자가 답한 메트릭이 사전에 있으면 → 그대로 사용
3. 없거나 모호하면 → metric-agreement-template 스킬의 표준 템플릿으로 1-pager 초안
4. 각 메트릭마다 채워야 할 항목들을 사용자에게 묻기:
   - 분자/분모 정의
   - 시간 단위 + 타임존
   - 세그먼트 차원
   - 제외 조건
   - 결측 처리
   - 최소 표본

## 출력

마크다운 합의서. PROFILE.md 결과 채널이
- `notion` 이면 Notion 호환 마크다운
- `confluence` 이면 Confluence 호환

마지막에 **품질 체크리스트** 표시 + "PM 에게 보내기 전 확인할 5가지" 요약.

## 활용 흐름

```
1. /metric-agreement 활성 라이더율 + 매칭률
   → 합의서 1-pager 작성
2. 사용자가 PM 에게 공유 (수동)
3. PM 합의 후 → /analysis-brief 로 진짜 분석 시작
4. 분석 종료 시 → /notion-export 로 결과 + 합의서 같이 첨부
```

## 안전

- 합의서를 자동으로 외부 전송 X (PM 에게 직접 공유는 사용자가)
- 메트릭 정의가 도메인 사전에 추가되어야 한다면 → `/das-config` 로 도메인 메트릭 사전 업데이트 안내
