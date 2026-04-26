---
description: CSV/DataFrame → EDA 노트북 자동 생성 (pandas + 시각화 + 한국어 설명)
argument-hint: [csv 파일 경로 또는 데이터 설명]
---

# /eda — EDA 자동화

## 인자: $ARGUMENTS

빈 인자면 사용자에게: 어떤 데이터? (파일 경로 or BI 다운로드 CSV)

## 절차

1. **파일 존재 확인 + 첫 100줄 read** (큰 파일은 head로만)
2. **`pii-sentinel` 에이전트** 빠르게 호출 — PII 컬럼 감지
   - PII 발견 시: 마스킹 가이드 출력하고 사용자 컴펌 후 진행 (또는 `PII_OK.flag` 안내)
3. **`eda-runner` 에이전트** 호출 — 다음을 생성:
   - 컬럼 타입·결측·고유값 요약
   - 수치형: 분포·이상치·기초 통계
   - 범주형: 빈도·top-N
   - 시간형: 시간대별 추세 (라이더 도메인이면 시간×지역 교차 권장)
   - 권장 추가 분석 3개 (자동으로 하지는 말고 제안만)
4. **출력 형식**: PROFILE.md 의 결과 채널이
   - `notion` → 마크다운 (이미지 자리에 placeholder)
   - `slack` → TL;DR + 숫자 3개
   - 둘 다 → 마크다운 + 슬랙 요약 두 가지

## 안전

- 파일 전체를 LLM 프롬프트에 절대 넣지 않음 (대용량 가능)
- pandas 코드를 `eda.ipynb` 또는 `eda.py` 로 작성하고, **사용자가 직접 실행** 안내 (자동 실행 X)
- 시각화 라이브러리: matplotlib/seaborn 디폴트 (한국어 폰트 설정 코드 포함)
