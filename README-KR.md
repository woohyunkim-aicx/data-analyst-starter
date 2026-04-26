# data-analyst-starter

[English](./README.md) | [한국어](./README-KR.md)

> 한국 데이터 분석가용 Claude Code 부트스트래퍼 플러그인.
> 환경 진단 → 2차 인터뷰 → additive 세팅 적용. **기존 세팅을 절대 건드리지 않습니다.**

![Version](https://img.shields.io/badge/version-0.1.0-blue) ![License](https://img.shields.io/badge/license-MIT-green) ![Korean PII](https://img.shields.io/badge/PII-한국%20패턴-red)

## 5분 설명

데이터 분석가가 클로드 코드를 처음 쓸 때 가장 어려운 게 두 가지입니다:
1. **세팅 부담** — 무엇을 어떻게 세팅해야 할지 모름
2. **PII 사고 위험** — 회사 데이터(특히 라이더·고객)를 외부 LLM에 흘리면 큰일

이 플러그인은 그 두 가지를 해결합니다:
- 설치 후 `/das-init` 실행 → 환경 진단하고, 7개 정도 질문 답하면, 분석가용 세팅이 한 번에 깔립니다
- PII 가드(휴대폰·주민번호·이메일 등)가 기본 ON — 프롬프트·파일·Bash 어디서든 차단

## 무엇이 깔리나

| 종류 | 개수 | 목록 |
|---|---|---|
| 슬래시 커맨드 | 16 | `/das-init`, `/das-memory`, `/sql-help`, `/eda`, `/analysis-brief`, `/metric-agreement`, `/pre-share`, `/notion-export`, `/slack-summary`, `/zeppelin-import`, `/redash-fetch`, `/pii-scan`, `/das-status`, `/das-config`, `/das-detect`, `/das-uninstall` |
| 서브에이전트 | 5 | `sql-mentor` (sonnet), `data-explainer` (sonnet), `analysis-planner` (**opus**), `eda-runner` (sonnet), `pii-sentinel` (sonnet — haiku 미사용) |
| 스킬 | 15 | BigQuery / Presto / Spark / pandas / 분석가 프레임워크 / 1-pager / Notion·Slack 포맷 / PII 마스킹 / 도메인 사전 / Redash·Zeppelin / 통계 검정 / 대용량 처리 / 메트릭 합의 / **공유 전 체크리스트** |
| 운영 정책 | 5 | `RULES.md` (10개 영구 규칙) / `TRIGGERS.md` (자동 트리거 매트릭스) / `PIPELINES.md` (6개 워크플로우 체인) / `CODING-STANDARDS.md` / `SKILL-PRIORITY.md` |
| 메모리 | 4-type | user (PROFILE.md) / feedback / project / reference + MEMORY.md 인덱스 |
| Hook | 3 | UserPromptSubmit + PreToolUse:Write\|Edit + PreToolUse:Bash (모두 PII 가드) |

## 설치

`INSTALL.md` 를 참조하세요.

## 첫 사용법

설치 후 클로드 코드 재시작 → 다음 명령:

```
/das-init
```

3단계 자동 진행:
1. **환경 진단** — `~/.claude/` 를 read-only 로 스캔, `CONFLICTS.md` + `IMPROVEMENT-PROPOSAL.md` 생성
2. **2차 인터뷰** — 7개 질문 (DW, BI, 결과 채널, PII 강도, 도메인 메트릭, 라이더 ID 패턴, 글로벌 import 여부)
3. **Additive 적용** — 답변 → 플러그인 내부 PROFILE.md 작성, 외부 파일은 사용자 명시 동의 시만 한 줄 추가

## 자주 쓰는 흐름

### SQL 디버깅
```
/sql-help 이 쿼리 GROUP BY가 너무 느려요: SELECT region, COUNT(*) FROM rides ...
```
→ dialect 자동 인식 + 한국어 친절 설명 + 최적화 제안

### CSV → EDA
```
/eda ~/Downloads/rides_april.csv
```
→ PII 스캔 → 컬럼 요약 → 분포·이상치 + 한국어 폰트 설정 코드 자동 포함

### 분석 1-pager
```
/analysis-brief 라이더 7일 활성화율 떨어진 원인 찾기
```
→ 가설·세그먼트·지표·실험 8섹션 작성

### Notion/Slack 변환
```
/notion-export <분석 결과 텍스트>
/slack-summary <분석 결과 텍스트>
```

## PII 가드

기본 동작:
- 프롬프트에 휴대폰 번호 같은 PII가 있으면 **차단**, 마스킹 안내
- Write/Edit 으로 만드는 파일에 PII 있으면 **차단**
- `curl`·`gh`·`aws s3 cp` 같은 외부 전송 명령에 PII 첨부 시 **차단**

일시 우회 (긴급한 분석에서 흐름 안 끊기게):
- 작업 폴더에 빈 파일 `PII_OK.flag` 생성 → 그 세션만 경고로 다운그레이드
- 세션 종료 후 반드시 삭제

수동 검사:
```
/pii-scan ~/Downloads/result.csv
```

## 충돌 정책

이 플러그인은 다음을 **절대** 하지 않습니다:
- 기존 `~/.claude/settings.json` 수정
- 기존 글로벌 `agents/` `skills/` `commands/` 의 파일 수정
- 다른 플러그인 비활성화·삭제

이 플러그인은 다음만 합니다:
- 자기 디렉토리(`~/.claude/plugins/data-analyst-starter/`) 안에서만 동작
- (선택) 글로벌 CLAUDE.md 에 한 줄 import 추가 — **사용자가 명시적 Yes 했을 때만**

## 제거

```
/das-uninstall
```

플러그인 디렉토리 삭제 + (있다면) 글로벌 import 한 줄 자동 정리.

## 라이센스 / 기여

MIT. v1 은 개인용 — 다른 분석가에게 공유 가능 (도메인 부분만 재정의하면 됨).

## 알려진 한계

- Claude Code 의 hook 시스템은 진화 중. 일부 OS / 버전에서 hook 미작동 가능 — `/das-status` 로 확인
- detect.sh 는 Bash 4+ 권장. macOS 디폴트 Bash 3.2 에서도 동작하도록 짰지만, 일부 패턴은 단순화됨
- 회사 보안 정책은 회사마다 다름 — 이 플러그인의 PII 패턴이 모든 정책을 커버한다고 단정하지 마세요. 추가 패턴은 `/das-config` 로
