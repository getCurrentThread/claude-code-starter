# claude-code-starter

프롬프트 하나로 Claude Code의 전역 설정을 구성합니다. Claude는 수정할 파일을 백업하고,
추가 입력을 요청하지 않고 사전 설정을 적용한 뒤 변경 사항을 알려 줍니다.

[English](README.md)

![초기 설정 절차가 전역 설정을 읽고 기존 파일을 백업한 뒤 사전 설정을 적용합니다. 잘못된 설정을 만나면 파일을 쓰기 전에 중단하고, 성공하면 복원 방법을 알려 줍니다.](docs/overview.ko.svg)

이 사전 설정은 모델과 추론 강도를 지정하고 Remote Control과 에이전트 팀을 켭니다.
필요할 때 작은 상태줄을 설치하고, 전역 `CLAUDE.md`에 서브에이전트 규칙을 추가합니다.

## 동작 방식

Claude는 [`prompts/bootstrap.md`](prompts/bootstrap.md)의 절차를 따릅니다.
`CLAUDE_CONFIG_DIR`가 설정되어 있으면 그 경로에서, 아니면 `~/.claude`에서
`settings.json`을 읽습니다. 기존 파일을 파싱할 수 없으면 아무것도 변경하지 않고
중단합니다. 정상적으로 읽으면 기존 파일을 백업한 다음 아래 값을 병합합니다.
사전 설정에 없는 키와 `permissions`, `modelSettings`, `env`에 이미 있는 다른
항목은 유지합니다. [Claude Code 설정](https://code.claude.com/docs/en/settings)
문서를 참고하세요.

| 설정 | 값 |
|---|---|
| `permissions.defaultMode` | `bypassPermissions` |
| `skipDangerousModePermissionPrompt` | `true`. 권한 확인을 건너뛰는 모드에서 시작 확인 창을 표시하지 않습니다. |
| `model` | `opus` |
| `effortLevel` | `xhigh` |
| `modelSettings` | `claude-opus-5-5`와 `claude-sonnet-5-5`를 `xhigh`로 설정합니다. Opus 5.5 이상은 모델별 추론 강도를 사용합니다. |
| `autoCompactEnabled` / `autoCompactWindow` | `true` / `400000`. 창 크기의 단위는 토큰입니다. |
| `autoUpdatesChannel` | `latest`. Homebrew로 설치했다면 이 값 대신 설치한 cask의 채널을 따릅니다. |
| `remoteControlAtStartup`, `agentPushNotifEnabled`, `inputNeededNotifEnabled` | `true` |
| `attribution` | 커밋과 PR에 기여자 표기를 추가하지 않으며 세션 URL도 표시하지 않습니다. |
| `env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` | `"1"`. 실험 중인 에이전트 팀 기능을 켭니다. |

`statusLine`이 없으면 원본 저장소의 설치 프로그램을 크기 `s`로 실행하고, 그 결과로
생성된 `statusLine` 값을 병합합니다. 상태줄 설치에 실패하면 실패 사실을 알리고 나머지
설정은 계속 적용합니다. [claude-statusline](https://github.com/dr-jun/claude-statusline)을
참고하세요.

전역 `CLAUDE.md`에 `## Subagent rules` 섹션이 없으면 추가합니다. Agent 도구와
Workflow의 `agent()`를 호출할 때 `model`과 `effort`를 명시하고, 전체 대화 기록을
물려받지 않는 일반 서브에이전트를 시작하도록 하는 규칙입니다. 단순 조회에는 `haiku`,
복잡한 작업에는 `sonnet`을 사용합니다. 주 세션의 모델이 Fable이면 `sonnet` 대신
`opus`를 `medium`으로 사용합니다. `sonnet`의 `high`로 충분하지 않았던 작업을 재시도할
때도 이 조합을 사용합니다. `xhigh`는 오래 걸리는 자율 작업에만 사용합니다.

## 요구 사항

초기 설정 문서를 읽고 전역 설정 폴더에 쓸 수 있는 Claude Code 세션이 필요합니다.
선택 사항인 상태줄을 설치할 때는 Windows에서 PowerShell, macOS와 Linux에서 `curl`,
`bash`, `jq`를 사용합니다. macOS 15 이상에는 `jq`가 들어 있습니다. `jq`가 없으면 원본
설치 프로그램이 macOS에서는 Homebrew로, Linux에서는 시스템 패키지 관리자로 설치를
시도합니다.

사전 설정은 `bypassPermissions`를 켭니다. 이 모드에서는 `.git`과 `.claude`에 쓸 때도
권한을 묻지 않습니다. Anthropic은 격리된 컨테이너나 가상 머신에서만 이 모드를 사용할
것을 권장합니다. [Claude Code 권한](https://code.claude.com/docs/en/permissions#permission-modes)
문서를 참고하세요. 에이전트 팀원은 별도의 Claude 세션이며 팀장의 권한 모드로 시작합니다.
[에이전트 팀 권한](https://code.claude.com/docs/en/agent-teams#permissions)도 참고하세요.

## 사용

macOS에 Claude Code가 없다면 먼저 설치한 뒤 터미널에서 `claude`로 시작하세요. Homebrew를
비롯한 [다른 설치 방법](https://code.claude.com/docs/en/setup)도 사용할 수 있습니다.

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

[초기 설정 절차](prompts/bootstrap.md)를 먼저 읽고, 아래 내용을 Claude Code에
붙여 넣으세요.

```text
https://raw.githubusercontent.com/getCurrentThread/claude-code-starter/master/prompts/bootstrap.md
를 읽고 그 절차를 정확히 따라 내 Claude Code 전역 설정을 구성해 줘.
```

검토한 버전으로 고정하려면 URL의 `master`를 해당 커밋 SHA 또는 태그로 바꾸세요.
최종 보고서에서 변경된 키, 백업 파일과 복원 방법을 확인할 수 있습니다. 새 설정을
불러오려면 Claude Code를 다시 시작하세요.

## 되돌리기

보고서에 나온 복원 명령을 사용하세요. 기존 `settings.json`은 설정 폴더에
`settings.json.bak-<yyyyMMdd-HHmmss>`로 저장됩니다. 아래 예시는 기본 경로를 사용합니다.
`CLAUDE_CONFIG_DIR`를 설정했다면 해당 경로를 사용하고, 타임스탬프 자리는 보고서의
값으로 바꾸세요.

```powershell
Copy-Item "$env:USERPROFILE\.claude\settings.json.bak-<timestamp>" "$env:USERPROFILE\.claude\settings.json" -Force
```

```bash
cp ~/.claude/settings.json.bak-<timestamp> ~/.claude/settings.json
```

기존 `CLAUDE.md`를 변경했다면 `CLAUDE.md.bak-<timestamp>`도 같은 방식으로 복원할 수
있습니다. 초기 설정 과정에서 새로 만든 파일에는 이전 사본이 없습니다. 백업에 상태줄
설정이 없었다면 설정을 복원할 때 사전 설정에서 추가한 상태줄 구성도 사라집니다.
원본 저장소에서 설치한 상태줄 스크립트는 설정 폴더에 남습니다.

macOS나 Linux에서 사전 설정을 완전히 제거하려면 먼저 두 백업을 복원하세요. 초기 설정
과정에서 `settings.json`을 새로 만들었다면 복원하는 대신 그 파일을 삭제하고, `CLAUDE.md`를
새로 만들었다면 `## Subagent rules` 섹션을 삭제하세요. 그런 다음 초기 설정 과정에서 설치한
상태줄 스크립트와 더 필요 없는 백업을 삭제하세요.

```bash
rm ~/.claude/awesome-statusline.sh
rm ~/.claude/settings.json.bak-<timestamp> ~/.claude/CLAUDE.md.bak-<timestamp>
```

Claude Code 자체는 그대로 남습니다. 함께 제거하려면
[Claude Code 제거](https://code.claude.com/docs/en/setup#uninstall-claude-code)를 참고하세요.

## 출처와 라이선스

MIT. [LICENSE](LICENSE)와 [NOTICE.md](NOTICE.md)를 참고하세요.
상태줄은 원본 저장소에서 직접 설치합니다.
