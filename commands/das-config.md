---
description: 플러그인 디폴트(PII 강도, DW 우선순위, 도메인 메트릭 등) 변경
---

# /das-config — 디폴트 변경

## 동작

PROFILE.md 가 있다면 Read 하고, 사용자에게 어떤 항목을 바꿀지 AskUserQuestion 으로 묻습니다:

1. PII 가드 강도 (strict / warn / info)
2. DW 우선순위
3. BI 도구 1순위
4. 결과 채널 1순위
5. 도메인 메트릭 사전 추가/수정 (자유 텍스트)
6. 라이더 ID 패턴 추가
7. 글로벌 import on/off

선택한 항목만 사용자에게 새 값을 받고, **PROFILE.md 의 해당 줄만 Edit** 으로 수정. 다른 줄은 절대 건드리지 않음.

전부 수정 후 `/das-status` 안내.

## 주의

- 라이더 ID 패턴 추가 시 `lib/pii-patterns.json` 의 `custom_keywords` 배열에 추가
- 글로벌 import on/off 변경 시 `apply-config.sh` 와 동일한 안전 마커 사용 (uninstall 시 자동 정리되도록)
