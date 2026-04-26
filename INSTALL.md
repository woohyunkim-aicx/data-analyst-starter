# Install / Uninstall

## 설치

이 플러그인은 두 가지 방식으로 설치 가능. 본인 환경에 맞게 선택.

### 방식 A: 디렉토리 직접 배치 (간단)

이 플러그인 폴더가 이미 `~/.claude/plugins/data-analyst-starter/` 에 있다면 추가 설치 작업 불필요.

다른 곳에 있다면:
```bash
mv /path/to/data-analyst-starter ~/.claude/plugins/
```

### 방식 B: Marketplace / 로컬 marketplace 등록

Claude Code 의 marketplace 에 로컬 repo 로 등록하는 방식 (팀 공유 시 권장):

```bash
# 1. 플러그인을 별도 git repo 로 분리
cd ~/.claude/plugins/data-analyst-starter
git init && git add . && git commit -m "initial"

# 2. Claude Code 에서 marketplace 추가
/plugin marketplace add ~/.claude/plugins/data-analyst-starter

# 3. 설치
/plugin install data-analyst-starter
```

## 활성화 확인

설치 후 클로드 코드를 재시작 (또는 `/plugin reload` 시도). 다음 명령이 인식되면 OK:

```
/das-status
```

출력에 다음이 보여야 합니다:
- `✅ PII 가드 hooks 등록됨`
- (PROFILE.md 가 없으면) `⚠️ PROFILE.md 없음 — /das-init 실행 권장`

## 첫 사용

```
/das-init
```

3단계 자동 진행. 약 5-10분 소요.

## 제거

### 표준 (안전, 깔끔)

```
/das-uninstall
```

자동으로:
1. 글로벌 CLAUDE.md 의 import 한 줄 정리 (있을 때만)
2. 사용자 컴펌 후 플러그인 디렉토리 삭제

### 수동 (전부 다 직접)

```bash
# 1. 글로벌 CLAUDE.md 에 추가된 import 라인 제거 (있다면)
#    아래 라인을 ~/.claude/CLAUDE.md 에서 직접 삭제:
#    @~/.claude/plugins/data-analyst-starter/PROFILE.md

# 2. 디렉토리 삭제
rm -rf ~/.claude/plugins/data-analyst-starter/

# 3. (선택) 작업 폴더에 만들어진 PII_OK.flag 정리
find ~/dev -name "PII_OK.flag" 2>/dev/null
# 발견된 파일은 보안상 삭제 권장
```

## 권한 요구사항

- macOS / Linux Bash 3.2+
- Python 3.6+ (apply-config.sh 에서 JSON 파싱용)
- Claude Code 가 hook 을 지원하는 버전

## 트러블슈팅

### `/das-init` 실행 시 hook 가 동작 안 함
- `~/.claude/plugins/data-analyst-starter/.claude-plugin/hooks.json` 존재 확인
- `~/.claude/plugins/data-analyst-starter/hooks/*.sh` 실행 권한 확인 (`chmod +x`)
- 클로드 코드 재시작

### PII 가드가 너무 자주 차단함
- `/das-config` 로 강도를 `warn` 으로 변경
- 또는 작업 폴더에 `PII_OK.flag` 생성 (세션 한정)

### 다른 플러그인과 명령 이름 충돌
- `/das-detect` 다시 실행 → CONFLICTS.md 확인
- 우리 플러그인 명령은 `das-` 프리픽스로 격리되어 있음 — 충돌 거의 없음

### 설치했는데 슬래시 커맨드가 안 보임
- `/plugin` 명령으로 활성화 상태 확인
- Claude Code 버전이 plugin 시스템을 지원하는지 확인 (최근 버전 권장)
