# 호환성과 실행 기록

Windows, macOS, Linux에서 Codex CLI, Claude Code, Gemini CLI를 쓰는 아홉 조합을 검사 대상으로 둔다. 운영체제와 프로세서의 지원 범위는 각 CLI를 따른다. Windows 로컬 설치에는 PowerShell 5.1 이상을 쓸 수 있다. Python 설치기와 선택형 보조 도구는 Python 3.10 이상을 사용한다.

## 2026-12-02 Windows 설치 검증 (0.8.2.3rc1)

직전 main의 [일반 검증](https://github.com/jhchoi0309/im-poet/actions/runs/46657103983)과 [아홉 CLI 조합 검사](https://github.com/jhchoi0309/im-poet/actions/runs/46657103965)는 Windows 러너에서도 통과했다. 그 환경에는 Git과 Python이 준비돼 있었다. 이번 Windows PC에서는 `py.exe`가 있어도 연결된 Python이 없었다. 또 로컬 Codex와 ChatGPT 계정에서 같은 이름의 스킬이 서로 다른 버전으로 조회됐다.

| 확인 대상 | 실행 결과 |
| --- | --- |
| Windows PowerShell 5.1 및 PowerShell 7 | Git과 Python을 검색 경로에서 제외하고 세 CLI의 프로젝트 폴더에 설치했다. 한글과 공백이 있는 경로, 재설치, 기존 파일 백업, 다른 스킬 보존, 원본 지문 불일치 시 중단을 두 셸에서 확인했다. |
| 로컬 Codex 사용자 설치 | 격리된 Windows 사용자 프로필에서 기본 명령으로 설치하고 28개 파일을 대조했다. |
| 링크로 요청한 Windows 프로젝트 설치 | 새 에이전트에 버전 브랜치 링크와 빈 프로젝트만 지정했다. 해당 경로에 설치된 28개 파일이 GitHub에서 받은 ZIP과 바이트 단위로 일치했다. |
| Windows에 내장된 Codex | 0.171.0-alpha.13.2의 `skills/list`가 새 프로젝트의 im-poet을 활성 상태로 반환했다. 응답의 절대 경로로 기존 사용자 설치와 구분했다. |
| 모델 적용 | 별도 Windows Work 에이전트가 새 프로젝트 경로의 RC를 직접 읽고 두 문장을 윤문했다. 지원자의 역할, 두 수치와 미확인 상태를 보존했다. |
| ChatGPT 계정용 ZIP | 단일 스킬 폴더와 28개 파일의 바이트, ZIP 재생성 결과를 대조했다. 새 계정에서 업로드를 완료한 뒤 대화창에서 호출하는 단계는 별도 확인 항목이다. |

Windows 사용자가 실행할 명령과 ChatGPT 업로드 경로는 [설치 안내](agent-install.md)에 있다.

RC 브랜치에서 [아홉 CLI 조합](https://github.com/jhchoi0309/im-poet/actions/runs/46851001246)이 모두 통과했다. [Windows 설치 및 운영체제별 Python 검사](https://github.com/jhchoi0309/im-poet/actions/runs/46851001321)에는 두 PowerShell의 실행 기록과 개별 테스트 결과가 있다.

로컬 Codex에서 인식을 다시 검사하려면 스킬을 설치한 프로젝트 경로를 `python scripts/probe_codex_skill.py "프로젝트 경로"`에 전달한다. 이 검사는 모델 요청 없이 Codex가 반환한 경로와 활성 상태를 확인한다. Windows에서는 PATH의 CLI 또는 데스크톱 앱이 제공한 실행 파일을 찾는다. `--codex "실행 파일 경로"`로 직접 지정할 수도 있다.

## 2026-12-01 지원서 편집 개정판의 로컬 설치 확인

Linux와 Python 3.12.14에서 Codex, Claude Code, Gemini CLI의 새 설치와 백업 없는 갱신을 실행했다. 세 경로에서 배포 파일의 바이트가 원본과 같았고 이웃 스킬을 보존했다. Gemini CLI 0.68.0은 사용자 경로와 공용 경로의 스킬을 인식했다. Claude Code 2.1.325는 시작을 확인했고 로그인 세션의 인식은 시험하지 않았다. Codex CLI 0.166.0과 설치된 0.172.0-alpha.2는 시작했지만 Work의 읽기 전용 상태 경로에서 app-server가 중단됐다. 격리한 SQLite 경로로 재시도해도 스킬 목록을 받지 못했다. 이번 개정판의 macOS와 Windows 네이티브 실행은 미검증이다. 테스트 77개 중 75개가 통과했고 Windows 전용 두 개는 생략했다.

## 검증 단계

| 단계 | 실제로 확인하는 것 |
| --- | --- |
| 패키지 설치 | 경로와 UTF-8 파일, 버전과 지문, 전체 파일의 일치 |
| 갱신 | 내용이 다른 이전 설치를 백업 없이 교체, 임시 이전 폴더 정리, 다른 스킬 보존 |
| 보조 도구 | 설치된 문자 검사와 바이트 계산, 표면 비교 도구의 실행 |
| CLI 시작 | 고정한 제공자 CLI의 `--version` |
| 스킬 인식 | CLI가 찾아낸 스킬의 이름과 경로, 활성 상태 |
| 모델 적용 | 로그인한 세션에서 원고를 처리하는 실제 생성 |

파일이 제자리에 놓였는지, 도구가 그 파일을 찾아 쓰는지, 실제로 원고를 어떻게 고치는지는 단계마다 결과를 기록한다.

## 직전 배포판 0.8.2.2의 아홉 조합

Linux와 Python 3.12.14에서 세 CLI의 설치 명령을 실행했다. 새 설치 후 한글과 공백이 있는 경로에서 백업 없이 교체하고, 원본과 설치 파일의 일치와 보조 도구 실행을 확인했다. 빌드와 문서 검사도 통과했다. 단위 테스트 76개 중 74개가 통과했고 Windows의 junction과 PowerShell 검사 두 개는 이 환경에서 건너뛰었다.

| 운영체제 | CLI | 설치, 백업 없는 갱신, 보조 도구 | CLI 시작 | 스킬 인식 |
| --- | --- | --- | --- | --- |
| Linux | Codex | 통과 | 0.166.0 실행 | 이 환경의 읽기 전용 경로에서 초기화가 중단되어 발견을 확인하지 못함 |
| Linux | Claude Code | 통과 | 2.1.325 실행 | 계정 세션의 발견 미실행 |
| Linux | Gemini CLI | 통과 | 0.68.0 실행 | 격리한 사용자 경로와 공용 별칭의 발견 통과 |
| macOS | Codex | 실행 전 | CI에서 확인 | CI에서 확인 |
| macOS | Claude Code | 실행 전 | CI에서 확인 | 계정 세션에서 확인 |
| macOS | Gemini CLI | 실행 전 | CI에서 확인 | CI에서 확인 |
| Windows | Codex | 실행 전 | CI에서 확인 | CI에서 확인 |
| Windows | Claude Code | 실행 전 | CI에서 확인 | 계정 세션에서 확인 |
| Windows | Gemini CLI | 실행 전 | CI에서 확인 | CI에서 확인 |

이번 실행에서는 설치와 보조 도구, CLI 시작과 가능한 범위의 스킬 인식을 확인했다. 로그인한 에이전트에게 링크를 보내 설치를 맡기는 과정과 원고 윤문은 별도 확인 항목이다. 앞선 버전의 실행 범위는 당시 자료에서 볼 수 있다. [0.8.0 공개 CI](https://github.com/jhchoi0309/im-poet/actions/runs/44085122317), [0.8.1 실행 결과](../evals/results/release-0.8.1.json)

## 자동화

[CLI 호환성 워크플로](../.github/workflows/cli-compatibility.yml)는 세 운영체제와 세 CLI를 교차해 아홉 작업을 실행한다. CLI 버전은 Codex 0.166.0, Claude Code 2.1.325, Gemini CLI 0.68.0으로 고정한다. 각 작업은 설치기의 `--host`와 `--project` 명령, 백업 없는 교체, 보조 도구를 직접 실행한다. 가능한 호스트에서는 실제 발견을 확인하고 결과 JSON을 보관한다. Claude의 계정 인증이나 유료 모델 요청은 이 검사 범위 밖이다.

[일반 검증 워크플로](../.github/workflows/validate.yml)는 세 운영체제와 Python 3.10, 3.13의 여섯 조합을 검사한다. Windows에서는 [네이티브 설치 검사](../tests/windows-install.ps1)를 Windows PowerShell 5.1과 PowerShell 7에서 실행한다. Python 테스트에는 배포 ZIP과 원본 파일을 대조하는 검사도 포함돼 있다.

커밋을 올리면 push 이벤트로 두 워크플로가 시작된다. 해당 커밋의 Actions에서 운영체제별 결과를 볼 수 있다. [이전 평가 기록](evaluation.md)

## 경로와 정책

설치기는 한글과 공백이 있는 경로, UTF-8 BOM과 CRLF 입력, 같은 이름의 실제 스킬, 링크와 Windows junction, 교체 도중의 복구를 다룬다. 기본 사용자 경로와 프로젝트 범위, 사용자 지정 `CLAUDE_CONFIG_DIR` 및 `GEMINI_CLI_HOME`을 구분한다. Gemini의 같은 범위에서는 기존 `.agents/skills/im-poet`이 우선한다.

Gemini가 신뢰하지 않는 프로젝트의 스킬을 건너뛰는 것은 호스트 정책이다. 검증기는 사용자 신뢰 규칙을 바꾸지 않고 새 격리 사용자 경로에서 목록과 공용 별칭을 확인한다. CLI의 실제 사용자 설정과 조직 정책, 비활성화 항목은 각 호스트에서 확인한다.

GitHub 업데이트, Mac의 로컬 설치, ChatGPT 계정 스킬의 갱신은 각각 별개다. Gemini 앱과 Antigravity의 기존 안내는 유지하지만 이 아홉 CLI 조합의 실측으로 합산하지 않는다.
