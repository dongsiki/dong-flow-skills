# dong-flow-skills (동플로우 + 4팩 디자인 스킬 자동 설치기)

**Antigravity · Codex · Claude Code**에서 공통으로 쓸 수 있는 **`동플로우(dong-flow)`** 워크플로우와 1티어 **4팩 UI/UX 디자인 스택**을 한 번에 설치해 주는 경량 스킬 패키지입니다.

> **AI 에이전트에게 설치를 맡길 때:**  
> 채팅창에 `"https://github.com/dongsiki/dong-flow-skills 이거 설치해 줘"`라고 보내면, 에이전트가 아래 설치 스크립트를 실행해 `dong-flow`와 5개 공식 오픈소스 업스트림 스킬(총 23개)을 자동으로 내려받아 장착합니다.

---

## 왜 경량 자동 다운로드 구조인가요?
이 저장소에는 직접 제작한 **`dong-flow`** · **`design-workflow`**와 설치 스크립트만 들어 있습니다.  
타 제작자의 오픈소스 스킬들은 파일을 무단 재배포하지 않고, 설치 시 **각 원작자의 공식 GitHub 저장소에서 직접 다운로드**합니다(상세 출처: [UPSTREAM.md](UPSTREAM.md)).

---

## 핵심 특징

1. **6단계 원스톱 실행 (`dong-flow`)**
   - `grill-me`(인터뷰로 모호함 제거) → `to-spec` → `to-tickets`(의존성 DAG 티켓) → `implement` → `code-review` → `retro`
2. **조건부 병렬 Worktree 공장 모드 ([PARALLEL-FACTORY.md](skills/dong-flow/PARALLEL-FACTORY.md))**
   - **직렬/병렬 4단계 게이트**로 기반·공용 파일은 직렬로 먼저 고정하고, 파일이 안 겹치는 독립 프론티어 티켓만 최대 4개 Worktree로 병렬 처리
   - 공용 파일 탈출 규칙 · 3회 연속 실패 감시/교체 · 순차 머지 큐(Refinery) 및 실패 시 원복 격리 · 라운드 종료 자동 청소 내장
3. **UI/UX·그래픽 디자인 트랙 + 충돌 없는 4팩 디자인 스택 ([DESIGN-TRACK.md](skills/dong-flow/DESIGN-TRACK.md))**
   - 단계별 역할 분리로 디자인 스킬끼리 규칙 충돌을 차단합니다:

| 단계 | 자동 장착 스킬 (원작자 공식 GitHub) | 역할 |
|---|---|---|
| **설계 · 방향** | `impeccable` *(신규 백지 페이지는 `hallmark` 택1)* + `design-workflow` | `DESIGN.md` 계약서 + 한글 타이포 고정 + 대표 시안 1회 확인 게이트 |
| **구현 · 마감** | `better-layout` · `better-colors` · `better-typography` · `better-ui` · `better-writing` · `better-accessibility` + `emil-design-eng` | 광학 정렬 · OKLCH 대비 · 자연스러운 모션/인터랙션 |
| **리뷰 · 시각 QA** | `impeccable` (`critique`/`audit`/`polish`) + `interface-review` | 제작자≠검수자 독립 브라우저/타일 Visual QA 루프 + Diff UI 회귀 검수 |

---

## 빠른 설치 (Git 필요 · 1줄 명령)

### Windows (PowerShell)
```powershell
git clone https://github.com/dongsiki/dong-flow-skills.git
cd dong-flow-skills
powershell -ExecutionPolicy Bypass -File .\install.ps1
```
- 특정 에이전트만 설치: `.\install.ps1 -Targets gemini,codex` (`gemini`, `codex`, `claude`)
- 구버전(`pocock-flow`, `ui-ux-pro-max`) 백업 후 정리 포함: `.\install.ps1 -RemoveDeprecated`
- 내 로컬 스킬(`dong-flow`, `design-workflow`)만 설치: `.\install.ps1 -SkipUpstream`

### macOS / Linux
```bash
git clone https://github.com/dongsiki/dong-flow-skills.git
cd dong-flow-skills
bash ./install.sh
```
- 특정 에이전트만 설치: `bash ./install.sh --targets gemini,codex`
- 구버전 정리 포함: `bash ./install.sh --remove-deprecated`

---

## 사용 방법
설치 후 **새 채팅**을 열고 아래처럼 말씀하시면 바로 6단계 동플로우가 시작됩니다:
- `"동플로우로 [만들고 싶은 기능/웹페이지] 진행해 줘"`
- 또는 `"dong-flow로 해줘"`

## 출처 및 라이선스
- 본 저장소(`dong-flow`, `design-workflow`, 설치 스크립트): [MIT License](LICENSE) (`design-workflow/references` 일부는 MIT VoltAgent `LICENSE-design-md` 따름)
- 자동 다운로드되는 5개 공식 업스트림 저장소 목록: [UPSTREAM.md](UPSTREAM.md)
