# im-poet 0.8.2.3rc1 배포 파일과 설치

| 용도 | 받을 파일 | 사용 방법 |
| --- | --- | --- |
| ChatGPT 계정의 스킬 | [im-poet.zip](https://raw.githubusercontent.com/jhchoi0309/im-poet/main/downloads/im-poet.zip) | **플러그인 → 스킬 → 추가 → 컴퓨터에서 업로드**에서 ZIP을 고른다. |
| Windows PC의 Codex, Claude Code, Gemini CLI | [GitHub 소스 ZIP](https://github.com/jhchoi0309/im-poet/archive/refs/heads/main.zip) | 압축을 푼 뒤 PowerShell 설치기를 실행한다. |
| macOS와 Linux의 로컬 CLI | [GitHub 저장소](https://github.com/jhchoi0309/im-poet) | 원본을 받아 Python 3.10 이상으로 설치한다. |
| 오프라인 설치 또는 Git 이력 복원 | 관리자가 생성한 `im-poet-0.8.2.3rc1-update.tar.gz` | 소스와 전체 main 이력, Gemini 앱용 폴더를 담은 패키지다. 아래 복원 절차를 사용한다. |

저장소 주소만 받은 에이전트는 해당 계정이나 PC에서 설치와 검증을 마친다. 자세한 절차와 화면에서 확인하는 방법은 [에이전트용 설치 안내](https://github.com/jhchoi0309/im-poet/blob/main/docs/agent-install.md)에 있다. 이번 배포의 고정 브랜치는 [v0.8.2.3rc1](https://github.com/jhchoi0309/im-poet/tree/v0.8.2.3rc1)이다.

## Windows PowerShell에서 로컬 설치

Windows PowerShell 5.1 또는 PowerShell 7에서 소스 ZIP을 받으려면 [README의 복사 가능한 명령](https://github.com/jhchoi0309/im-poet#windows-powershell에서-로컬-codex에-설치하기)을 사용한다. 이미 압축을 풀었다면 `SKILL.md`가 보이는 소스 폴더에서 다음을 실행한다.

```powershell
$installer = (Get-Item -LiteralPath '.\scripts\install-windows.ps1').FullName
Unblock-File -LiteralPath $installer
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $installer -HostName codex
if ($LASTEXITCODE -ne 0) { throw "설치 실패 (종료 코드 $LASTEXITCODE)" }
```

Claude Code는 `-HostName claude`, Gemini CLI는 `-HostName gemini`를 사용한다. WSL에서 에이전트를 실행한다면 해당 배포판의 홈과 아래 Linux 절차를 사용한다.

## macOS와 Linux에서 로컬 설치

GitHub에서 버전 브랜치를 받아 해당 사용자에게 설치한다. 대상 호스트가 Codex인 예다.

```bash
git clone --depth 1 --branch v0.8.2.3rc1 https://github.com/jhchoi0309/im-poet.git
cd im-poet
python3 scripts/install_for_agent.py --host codex
```

오프라인 배포 패키지는 빈 폴더에 풀고 그 안의 `im-poet-update/`에서 파일 목록과 지문을 검증한다. macOS에서는 `shasum -a 256 -c SHA256SUMS`, Linux에서는 `sha256sum -c SHA256SUMS`를 사용할 수 있다. 검증한 뒤 `im-poet/`에 들어가 위 설치 명령을 실행한다. Windows에서는 같은 폴더에서 PowerShell 설치기를 실행한다.

## 배포 파일 생성과 GitHub 반영

계정용 ZIP은 `im-poet/` 아래에 지침, 참고 문서, 스킬 메타데이터, 선택형 Python 도구 세 개와 라이선스, 버전 파일을 담는다. 소스 폴더에서 다음 명령으로 ZIP을 만들고 내용이 현재 원본과 일치하는지 검사한다. Windows에서 Python 런처를 쓴다면 `python3` 대신 `py -3`를 쓴다.

```bash
python3 scripts/package_chatgpt.py
python3 scripts/package_chatgpt.py --check
```

오프라인 패키지가 필요할 때는 릴리스 변경을 병합한 깨끗한 main 체크아웃에서 만든다. 산출물은 체크아웃 바깥에 둔다.

```bash
python3 scripts/package_release.py --output ../im-poet-0.8.2.3rc1-update.tar.gz
```

패키지 최상위의 `VERSION.json`에는 원본 커밋과 스킬 버전이 있다. `SHA256SUMS`는 패키지에 수록한 파일을 확인하는 데 쓰고, 소스 폴더의 `VERSION.json`은 설치할 스킬 파일의 지문을 확인하는 데 쓴다. Git 이력 복원이 필요하면 `im-poet-update/`에서 아래 명령을 실행한다.

```bash
git clone --branch main ./im-poet.bundle ../im-poet-restored
git -C ../im-poet-restored remote set-url origin https://github.com/jhchoi0309/im-poet.git
git -C ../im-poet-restored fetch origin
git -C ../im-poet-restored log --oneline --left-right origin/main...main
```

복원한 커밋을 GitHub에 반영할 때는 현재 원격 이력과 비교한 뒤 작업 브랜치로 push하고 main을 대상으로 PR을 연다. 스킬을 자신의 계정이나 PC에 설치하려는 사용자는 다운로드와 설치까지만 하면 된다. [호환성](compatibility.md), [평가 기록](evaluation.md)
