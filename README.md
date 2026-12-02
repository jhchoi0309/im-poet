# im-poet

**한국어 원고의 뜻과 사실을 살리면서 문장과 문단을 문학적으로 다시 쓰는 윤문 스킬입니다.**

AI가 쓴 글을 자연스럽게 고쳐 주는 스킬은 여럿 보았습니다. 수필, 에세이, 자기소개서, 블로그 글에서 어휘와 비유, 문단의 흐름까지 다루는 문학 윤문 스킬을 찾기 어려워 im-poet을 만들었습니다.

## 에이전트에 GitHub 링크를 보내 설치하기

Windows에서도 **ChatGPT Work, 로컬 Codex, Claude Code, Gemini CLI** 등 지금 쓰는 에이전트에 아래 메시지를 보내세요.

```text
https://github.com/jhchoi0309/im-poet
이 스킬을 지금 쓰는 도구에 설치해 줘.
```

이미 설치를 부탁했다면 다음 메시지에는 링크만 보내세요.

| 어디에서 쓸까요? | 설치와 첫 사용 |
| --- | --- |
| Windows ChatGPT Work 또는 웹의 **내 스킬** | Skills를 저장할 수 있는 에이전트가 계정에 가져옵니다. 직접 설치하려면 [im-poet.zip 다운로드](https://raw.githubusercontent.com/jhchoi0309/im-poet/main/downloads/im-poet.zip) 후 **플러그인 → 스킬 → 추가 → 컴퓨터에서 업로드**를 선택하세요. 검사와 설치가 끝나면 새 대화에 `@im-poet 아래 원고를 윤문해 줘`라고 입력하세요. |
| 내 PC의 **Codex** | 에이전트가 Windows 사용자 폴더의 `.agents\skills\im-poet`에 설치합니다. Codex에서 `$im-poet 아래 원고를 윤문해 줘`로 시작하세요. 직접 실행할 PowerShell 명령은 아래에 있습니다. |
| Claude Code 또는 Gemini CLI | 각 CLI에서 링크로 설치를 요청하세요. 완료 후 Claude는 `/im-poet`, Gemini는 `gemini skills list --all`로 확인하세요. |

ChatGPT의 스킬 메뉴와 계정 저장 기능은 계정과 워크스페이스 설정에 따라 다릅니다. 스킬 메뉴가 없는 대화에서는 아래의 붙여 넣기용 지침을 쓸 수 있습니다. [에이전트용 설치 안내](docs/agent-install.md), [OpenAI 스킬 도움말](https://help.openai.com/ko-kr/articles/20001066-skills-in-chatgpt)

## 설치 후 에이전트에서 써 보기

설치한 에이전트에 원고와 원하는 수정 범위를 보내세요. 일반 ChatGPT 대화에서는 [붙여 넣기용 지침](prompts/im-poet.md)을 먼저 보낸 뒤 같은 방식으로 요청할 수 있습니다.

```text
아래 글을 문학적으로 윤문해 줘. 원문에 있는 사실과 내 말투는 살려 줘.

[원고]
```

자기소개서는 지원 직무와 문항을 함께 보내면 좋습니다. “이 문항만 따로 제출해. 내가 맡은 일이 드러나게 자연스럽게 다듬어 줘”라고 하면 이미 잘 읽히는 문장은 살립니다. 메모만 있다면 “이 직무와 관련 있는 경험을 골라 첫 문단을 써 줘”라고 요청하세요. 경험을 문학적으로 풀어 쓰고 싶을 때는 원하는 분위기를 덧붙여 주세요.

## 예시 문장

| 원문 | 윤문 |
| --- | --- |
| 사진을 고르다가 지난겨울에 찍은 골목 사진 한 장을 오래 바라봤다. | 사진을 고르다 한참 들여다본 건 지난겨울에 찍은 골목 사진 한 장이었다. |
| 현재 인력으로 시범 운영을 주 2회까지 할 수 있는지는 아직 확인하지 않았다. | 지금 인력으로 시범 운영을 주 2회까지 감당할 수 있을지는 아직 확인 전이다. |

<details>
<summary>독서, 여행, 사진, 연애, 겨울, 인공지능 예시 여섯 쌍 더 보기</summary>

| 글 | 원문 | 윤문 | 달라진 점 |
| --- | --- | --- | --- |
| 겨울 | 그러나 눈의 아름다움은 오래 지속되지 않는다. 시간이 흐르면 눈은 녹아 사라지고, 하얗게 빛나던 거리는 다시 본래의 모습으로 돌아간다. | 눈은 오래 머물지 않는다. 시간이 지나 녹고 나면 하얗게 빛나던 거리는 제 모습으로 돌아간다. | 첫 문장에서 눈에 시선을 두고, 다음 문장에서 거리로 옮깁니다. |
| 여행 | 우리가 여행지에서 마주하는 것은 단순히 아름다운 배경이 아니라, 누군가에게는 너무나 익숙하고 평범한 하루의 일부다. | 내 눈에는 여행지의 풍경인 곳이 누군가에게는 평범한 하루의 자리다. | 여행자의 눈에 들어온 풍경을 누군가의 일상으로 보여 줍니다. |
| 인공지능 | 인공지능은 산업의 생산성을 높이고 새로운 직업과 서비스를 만들어 낼 가능성을 가지고 있다. | 인공지능은 산업의 생산성을 높이고 새로운 직업과 서비스를 만들 가능성이 있다. | 발전이 일어날 수 있다는 전망을 그대로 남겼습니다. |
| 독서 | 우리는 종종 독서량을 숫자로 기록하고, 읽은 책의 목록을 성취의 증거처럼 여기곤 한다. 물론 꾸준히 책을 읽는 습관은 의미 있는 노력이다. 하지만 독서가 하나의 경쟁이나 자기계발을 위한 도구로만 남게 된다면, 책이 가진 본래의 깊이를 충분히 경험하기 어려울 수 있다. | 읽은 권수를 기록하고 목록을 성취의 증거로 삼기 쉽다. 꾸준히 읽는 습관은 그 자체로 의미 있는 노력이지만, 독서가 경쟁이나 자기계발의 도구로만 남으면 책의 깊이를 충분히 만나기 어려울 수 있다. | 꾸준히 읽는 습관의 가치를 인정한 뒤, 경쟁에 치우칠 때의 문제를 짚습니다. |
| 사진 | 카메라가 기록한 이미지는 실제 세계의 일부이지만, 동시에 사진가의 의도와 관점이 반영된 결과이기도 하다. | 카메라에 기록된 것은 실제 세계의 일부이지만, 그 이미지에는 찍는 사람의 의도와 관점도 들어 있다. | ‘사진가의 의도가 반영된 결과’를 ‘찍는 사람의 의도도 들어 있다’로 풀었습니다. |
| 연애 | 이러한 작은 배려들은 겉으로 보기에는 평범하지만, 오랜 시간 쌓이면서 두 사람 사이에 신뢰와 안정감을 만들어 낸다. | 겉으로 평범해 보이는 행동이 오랜 시간 쌓여 두 사람 사이에 신뢰와 안정감을 만든다. | 앞서 나온 배려가 쌓이며 신뢰와 안정감이 생긴다는 뜻을 간결하게 전합니다. |

</details>

## 원고는 어디서 처리하나요?

**원고는 평소 쓰는 AI 서비스에서 처리합니다.** 대화 기록과 보관, 모델 개선 설정은 그 서비스의 계정 정책을 따릅니다. [ChatGPT 데이터 제어](https://help.openai.com/en/articles/7730893-data-controls-in-chatgpt)

로컬 설치기는 스킬 파일을 PC에 복사합니다. 선택형 Python 보조 도구 세 개는 지정한 파일을 읽어 금지 문자, 바이트 수, 문장 길이 등을 확인합니다. 설치기와 보조 도구에 원고를 수집해 제작자에게 보내는 기능은 없으며, 별도 가입이나 API 키가 필요하지 않습니다. [PowerShell 설치기](scripts/install-windows.ps1), [Python 설치기](scripts/install_for_agent.py), [문자 검사](scripts/check_output.py), [바이트 계산](scripts/count_text.py), [전후 비교](scripts/review_rewrite.py)

## Windows PowerShell에서 로컬 Codex에 설치하기

파일을 쓸 수 있는 작업 폴더에서 Windows PowerShell 5.1 또는 PowerShell 7을 열고 아래 블록을 한 번 실행하세요. 현재 위치에 `im-poet-…` 폴더를 만들어 GitHub 소스를 받고, 파일 지문을 검사한 뒤 사용자 폴더에 설치합니다. Git과 Python은 필요 없습니다. 기존 설치 내용이 다르면 백업 경로를 표시합니다.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $work = New-Item -ItemType Directory -Path (Join-Path (Get-Location).Path ("im-poet-" + [guid]::NewGuid()))
    $zip = Join-Path $work.FullName 'source.zip'
    Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/jhchoi0309/im-poet/archive/refs/heads/main.zip' -OutFile $zip
    Expand-Archive -LiteralPath $zip -DestinationPath $work.FullName
    $installer = Join-Path $work.FullName 'im-poet-main\scripts\install-windows.ps1'
    Unblock-File -LiteralPath $installer
    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $installer -HostName codex
    if ($LASTEXITCODE -ne 0) { throw "설치 실패 (종료 코드 $LASTEXITCODE)" }
}
```

Claude Code는 마지막 명령의 `-HostName codex`를 `-HostName claude`로, Gemini CLI는 `-HostName gemini`로 바꾸세요. 위 명령의 실행 정책은 설치기를 실행하는 프로세스에만 적용됩니다. [설치기 소스](scripts/install-windows.ps1), [프로젝트별 설치](docs/agent-install.md)

## macOS와 Linux 터미널에서 직접 설치하기

Git과 Python 3.10 이상이 필요합니다.

```bash
git clone https://github.com/jhchoi0309/im-poet.git
cd im-poet
python3 scripts/install_for_agent.py --host codex
```

Claude Code는 `--host claude`, Gemini CLI는 `--host gemini`를 지정합니다. [설치 안내](docs/agent-install.md), [Gemini 앱](docs/gemini-app.md), [호환성과 확인 범위](docs/compatibility.md)

## 어떤 연구를 참고했나요?

문장이 달라져도 원문의 주장과 조건이 남았는지 따로 확인합니다. 이 기준은 텍스트 문체 변환 연구에서 가져왔습니다. 한국어 문체론과 수필 연구는 반복과 말끝이 글 안에서 어떤 일을 하는지 보는 데 참고했습니다.

논문 50편과 후속 문헌 5편은 본문 구간, 초록, 색인 조각, 서지 가운데 어디까지 확인했는지 남겼습니다. 작품 100편의 판본을 확인했고, 그중 12편은 반복과 화자의 시선, 끝맺음을 읽어 메모했습니다. [대표 문헌과 적용 기준](docs/research.md), [평가 기록](docs/evaluation.md)

[변경 이력](CHANGELOG.md) | [패키지 설치와 GitHub 업로드](docs/package-usage.md)
