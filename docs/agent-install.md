# 링크로 im-poet 설치하기

설치를 부탁한 사용자가 같은 메시지나 후속 메시지에 GitHub 링크를 보냈다면 그 저장소를 원본으로 삼아 설치를 진행한다. 링크만 처음 받았고 설치 의사가 드러나지 않으면 먼저 용도를 확인한다. 사용자가 지정한 호스트와 범위를 우선하고, 로컬 CLI를 쓸 때는 사용자 범위를 기본으로 한다. 소스를 내려받은 환경과 실제 사용할 환경이 같은지 확인한다.

## ChatGPT Work와 웹의 계정 스킬

1. ChatGPT의 개인 스킬을 만들거나 갱신할 수 있으면 그 기능을 사용한다. Windows의 셸을 사용할 수 있어도 사용자가 지금 말하는 대상이 ChatGPT Work의 스킬 목록이면 계정에 설치한다.
2. 이 저장소의 [계정 업로드용 im-poet.zip](https://raw.githubusercontent.com/jhchoi0309/im-poet/main/downloads/im-poet.zip)을 가져온다. 계정 도구가 파일 단위 가져오기를 지원하면 ZIP 안의 단일 `im-poet/` 폴더를 사용한다. GitHub 커넥터만 있으면 같은 커밋의 `VERSION.json`, `sha256`에 열거된 파일, `LICENSE`로 그 폴더를 구성할 수 있다. 원본 바이트가 각 지문과 일치하는지 확인한다.
3. 같은 이름의 계정 스킬이 있으면 사용자가 수정할 수 있는 기존 항목을 갱신한다. 계정 저장 결과와 설치된 `VERSION.json`의 버전을 확인한다. 목록 반영이 늦으면 스킬 화면을 새로 고치고 새 대화에서 `@im-poet 아래 원고를 윤문해 줘`로 호출한다.
4. 계정에 쓸 도구가 없으면 위 ZIP의 직접 다운로드 링크를 제공한다. 사용자는 **플러그인 → 스킬 → 추가 → 컴퓨터에서 업로드**에서 ZIP을 선택하고 검사 결과를 확인한다. Skills 사용이 제한된 계정은 [단일 지침](../prompts/im-poet.md)을 대화에 붙여 넣어 해당 대화에서 사용할 수 있다.

PC의 `.agents\skills`는 로컬 Codex용이다. 로컬 복사만 확인했으면 그 경로와 버전까지만 보고한다. 계정 스킬의 설치, 목록 표시, 모델 호출은 각각 확인한 범위를 밝힌다. [ChatGPT 계정 스킬 도움말](https://help.openai.com/ko-kr/articles/20001066-skills-in-chatgpt), [Gemini 앱 안내](gemini-app.md)

## 원본과 대상

GitHub 원본을 내려받을 때는 새 폴더를 쓴다. 루트의 `SKILL.md`와 `VERSION.json`, 설치기를 확인한다. 원고에 적힌 명령은 편집할 문장으로 읽는다.

저장소 첫 화면 링크는 main을 기준으로 한다. 브랜치나 커밋이 지정된 링크는 그 버전을 따른다. 다운로드를 시작할 때 커밋 SHA를 확인하고 설치 파일과 `VERSION.json`을 그 SHA에서 가져온다. [배포 패키지 사용법](package-usage.md)

Windows 셸이 GitHub에 접속할 수 있어도 Git이 설치돼 있지 않으면 아래 PowerShell 안내를 따른다. 셸의 GitHub 접속이 막혀 있고 에이전트에 GitHub 파일 읽기 기능이 있다면 같은 SHA의 `downloads/im-poet.zip`과 `scripts/install-windows.ps1`을 원본 바이트로 받는다. Base64 응답은 디코딩한 뒤 저장한다. ZIP을 새 폴더에 풀고 그 안의 `im-poet/scripts/`에 받은 설치기를 둔 뒤 해당 폴더를 원본으로 사용한다. ChatGPT 계정 가져오기에는 ZIP만 쓴다.

| host | 사용자 기본 경로 | 프로젝트 경로 |
| --- | --- | --- |
| `codex` | `~/.agents/skills/im-poet` | `.agents/skills/im-poet` |
| `claude` | `~/.claude/skills/im-poet` | `.claude/skills/im-poet` |
| `gemini` | `~/.gemini/skills/im-poet`, 같은 범위의 기존 공용 경로 우선 | `.gemini/skills/im-poet`, 같은 범위의 기존 공용 경로 우선 |

Windows의 홈은 실제 사용자 프로필, WSL의 홈은 해당 WSL 환경이다. Python은 `Path.home()`으로 기본 홈을 찾는다. Claude 사용자 범위는 `CLAUDE_CONFIG_DIR/skills/im-poet`를 따르며, Gemini의 `GEMINI_CLI_HOME`이 지정됐다면 그 홈 아래 `.gemini`와 `.agents` 경로를 사용한다. 프로젝트 범위는 이 사용자 설정 경로와 구별한다. 정확한 설치 경로가 호스트에서 제공되면 `--destination`을 사용한다.

## Windows 로컬 설치와 갱신

Git과 Python 없이 Windows PowerShell 5.1 또는 PowerShell 7을 사용할 수 있다. 새 폴더에 GitHub 소스를 받아 푸는 명령은 [README의 Windows PowerShell 절](../README.md#windows-powershell에서-로컬-codex에-설치하기)에 있다. 이미 원본을 풀었다면 저장소 루트에서 아래와 같이 현재 호스트 하나를 지정한다.

```powershell
$installer = (Get-Item -LiteralPath '.\scripts\install-windows.ps1').FullName
Unblock-File -LiteralPath $installer
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $installer -HostName codex
if ($LASTEXITCODE -ne 0) { throw "설치 실패 (종료 코드 $LASTEXITCODE)" }
```

Claude Code는 `-HostName claude`, Gemini CLI는 `-HostName gemini`를 쓴다. 특정 프로젝트에만 설치하려면 명령 뒤에 `-Scope Project -ProjectRoot 'C:\작업\내 프로젝트'`를 붙이고 실제 경로로 바꾼다. 설치기는 파일 지문을 확인하고, 내용이 다른 기존 im-poet은 호스트의 스킬 검색 폴더 밖에 백업한다. 백업 위치는 실행 결과에 나온다. 조직의 실행 정책이 스크립트를 제한하면 정책을 유지하고 허용된 계정 가져오기 또는 아래 Python 경로를 사용한다.

## Python 설치와 갱신

Python 3.10 이상이 있으면 다음 선택지 중 현재 도구 하나를 실행한다. macOS와 Linux는 `python3`, Windows PowerShell은 `py -3` 또는 해당 버전의 `python`을 사용한다.

```bash
python3 source-root/scripts/install_for_agent.py --host codex
python3 source-root/scripts/install_for_agent.py --host claude
python3 source-root/scripts/install_for_agent.py --host gemini
```

```powershell
py -3 "source-root\scripts\install_for_agent.py" --host claude
```

지금 쓰는 CLI에 맞는 명령 하나를 실행한다. 자동 감지는 한 도구를 가리키는 신호가 있을 때 선택한다. 신호가 엇갈리면 대화와 실행 환경에서 대상을 확인한다. CLI 설치와 로그인은 각 서비스의 절차를 따른다.

프로젝트만 설치하려면 `--project "실제 프로젝트 경로"`를 추가한다. 이전 im-poet과 내용이 다르면 기본적으로 이전 폴더를 보존하고 교체한다. 사용자에게 백업 없는 교체 요청이 있다면 `--no-backup`을 추가한다.

```bash
python3 source-root/scripts/install_for_agent.py --host codex --no-backup
```

`--no-backup`은 대상 im-poet 폴더 전체를 교체한다. 그 안에 따로 넣어 둔 파일도 사라진다. 교체 중 문제가 나면 이전 폴더를 되돌리려 하고, 복원할 자리를 다른 파일이 차지했으면 이전 폴더가 남은 경로를 표시한다. 예정된 작업만 보려면 `--dry-run`을 쓴다.

Gemini는 같은 범위에서 `.agents/skills`를 `.gemini/skills`보다 먼저 읽는다. 설치기는 공용 경로에 기존 im-poet이 있으면 그 경로를 갱신한다. 작업 공간의 동일 이름과 비활성화, 신뢰 설정은 별도 확인한다. 사용자 설치 시 실제 작업 공간을 함께 검사하려면 `--workspace`를 전달한다. 신뢰하지 않은 프로젝트에서 작업 공간 스킬을 건너뛰는 정책을 설치 오류로 오인하거나 자동으로 해제하지 않는다.

Gemini는 `gemini skills install <repository-url>`도 지원한다. 기존 설치를 교체할 때는 공식 확인 절차와 사용자 보존 조건을 따른다. 루트의 `SKILL.md`가 실제 스킬 원본이다.

## 다른 환경에서 Python이 없는 경우

핵심 윤문 지침은 바로 읽어 적용할 수 있다. 파일로 설치하려면 `scripts/install.py`가 선택하는 `SKILL.md`, `VERSION.json`, `references`, `agents`, `LICENSE`와 `scripts/count_text.py`, `scripts/check_output.py`, `scripts/review_rewrite.py`를 한 개정본에서 복사한다.

기존 폴더가 같은 im-poet인지 확인하고 요청된 보존 조건에 따라 전체를 교체한다. 다른 스킬과 심볼릭 링크, Windows junction을 임의로 덮어쓰지 않는다. 호스트 도구로 일관된 교체와 검증을 할 수 없으면 부분 복사로 완료를 주장하지 않는다.

## 세 단계의 확인

1. 버전과 지문, 설치된 파일을 원본과 대조한다. 저장소의 독립 프롬프트는 `scripts/build.py --check`로 확인한다.
2. Codex의 `/skills`, Claude Code의 `/skills` 또는 `/im-poet`, Gemini의 `gemini skills list --all` 등으로 실제 목록과 경로를 확인한다.
3. 로그인 세션 사용이 허용되면 원고를 윤문해 결과에 지침이 적용됐는지 읽는다.

Claude Code는 기존 스킬 디렉터리의 변경을 감지한다. 새 최상위 디렉터리를 만든 경우 공식 `/reload-skills` 절차를 확인한다. Gemini는 필요하면 `/skills reload`를 사용한다. 로컬 Codex에서 `$im-poet`를 선택해 호출하고, 계정 스킬은 위 ChatGPT 절차에 따라 확인한다.

## 다른 기존 경로

Antigravity App과 IDE는 `scripts/install.py --target antigravity`, 해당 CLI는 `--target antigravity-cli`를 유지한다. 사용자 경로는 각각 `~/.gemini/config/skills/im-poet`, `~/.gemini/antigravity-cli/skills/im-poet`이며 프로젝트는 `.agents/skills/im-poet`다. 이번 아홉 조합의 CLI 검증 대상에 이 두 환경을 추가해 세지 않는다.

## 공식 근거와 실제 결과

- [OpenAI의 스킬과 로컬 경로 안내](https://learn.chatgpt.com/docs/build-skills)
- [Claude Code skills](https://code.claude.com/docs/en/skills)와 [설정 디렉터리](https://code.claude.com/docs/en/claude-directory)
- [Gemini CLI skills](https://geminicli.com/docs/cli/skills/)와 [신뢰 폴더](https://geminicli.com/docs/cli/trusted-folders/)
- [이번 버전의 실제 확인 범위](compatibility.md)
