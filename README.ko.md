[English](README.md) | 한국어

# claude-ipc

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![Claude Code](https://img.shields.io/badge/Claude_Code-Plugin-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![tmux](https://img.shields.io/badge/requires-claude--tmux--session-1BB91F)](https://github.com/kungbi/claude-tmux-session)

**Claude Code 세션 간 IPC. tmux 세션 사이에서 작업을 위임하세요.**

_한 Claude 세션이 작업을 보내면, 다른 세션이 처리하고, 결과가 자동으로 돌아옵니다._

[빠른 시작](#빠른-시작) • [명령어](#명령어) • [작동 방식](#작동-방식) • [요구사항](#요구사항)

---

## 빠른 시작

**Step 1: 설치**

```bash
/plugin marketplace add https://github.com/kungbi/claude-ipc.git
/plugin install claude-ipc
```

**Step 2: 작업 전송**

```
/claude-ipc:send
```

끝입니다. 세션을 선택하고 작업을 설명하면, 완료되면 결과가 돌아옵니다.

---

## 왜 claude-ipc인가?

- **제로 오버헤드** — 파일 기반 IPC, 외부 서비스나 데몬 불필요
- **tmux 네이티브** — [claude-tmux-session](https://github.com/kungbi/claude-tmux-session) 위에 구축
- **OMC 의존성 없음** — 순수 파일과 tmux만 사용, 모든 Claude Code 환경에서 동작
- **비동기 결과** — 작업을 보내고 계속 코딩하세요. 결과는 준비되면 도착
- **단순한 JSON 형식** — 작업 파일이 사람이 읽기 쉽고 디버깅이 간단

---

## 명령어

| 명령어 | 설명 |
|--------|------|
| `/claude-ipc:send` | 세션을 선택하고 작업을 전송 |
| `/claude-ipc:work` | 이 세션으로 전송된 대기 중인 작업 처리 (실행 전 명시적 승인 요청) |
| `/claude-ipc:recv` | 완료된 작업의 결과 수신 및 표시 |
| `/claude-ipc:clean` | 7일 이상 지난 `sent/`, `outbox/` 파일 정리 |

---

## 작동 방식

```
Session A  →  /claude-ipc:send  →  대상 세션 선택  →  작업 파일 작성  →  B에 알림
Session B  →  /claude-ipc:work  →  작업 처리       →  결과 작성       →  A에 알림
Session A  →  /claude-ipc:recv  →  결과 읽기
```

### 파일 구조

```
~/.claude/ipc/
├── inbox/
│   └── <대상-세션>/
│       ├── <작업-id>.json        # 대기 중인 작업
│       ├── .rejected/            # 수신자가 명시적으로 거절한 작업
│       └── .failed/              # 잘못된 형식 / 파싱 실패한 작업 파일
├── outbox/
│   └── <발신-세션>/
│       ├── <작업-id>.json        # 완료된 결과 (status: done | failed)
│       └── .failed/              # 잘못된 형식 / 파싱 실패한 결과 파일
└── sent/
    └── <발신-세션>/
        └── <작업-id>.json        # 발신자 측 전송 작업 로그
```

### 메시지 형식

`id` 형식은 `<ms-epoch>-<8자리 hex>`이며 `^[0-9]+-[a-f0-9]{8}$` 정규식과 일치합니다. `id`의 앞부분 타임스탬프는 `created_at`과 동일한 시각을 나타냅니다.

```json
{
  "id": "1745625600000-a1b2c3d4",
  "from": "claude_3f0fe706",
  "to": "claude_7a3b8fbb",
  "task": "~/app/logs/error.log 로그를 요약해줘",
  "status": "done",
  "created_at": "2026-04-26T01:00:00Z",
  "result": "치명적 오류 3건 발견...",
  "completed_at": "2026-04-26T01:00:45Z"
}
```

작업이 실패한 경우 결과 파일은 동일한 상위 집합(superset) 형식이지만 `status: "failed"`, `result: null`, 그리고 `error` 필드를 포함합니다:

```json
{
  "id": "1745625600000-a1b2c3d4",
  "from": "claude_7a3b8fbb",
  "to": "claude_3f0fe706",
  "task": "~/app/logs/error.log 로그를 요약해줘",
  "created_at": "2026-04-26T01:00:00Z",
  "status": "failed",
  "result": null,
  "error": "Log file not found",
  "completed_at": "2026-04-26T01:00:12Z"
}
```

### 상태 값

| 상태 | 설명 |
|------|------|
| `pending` | 작업 수신됨, 아직 처리 전 |
| `done` | 작업 완료, 결과 사용 가능 |
| `failed` | 작업 실패, `error` 필드 참조 |

---

## 요구사항

| 요구사항 | 설명 |
|---------|------|
| [Claude Code](https://docs.anthropic.com/en/docs/claude-code) | CLI 도구 (활성 세션 필요) |
| [claude-tmux-session](https://github.com/kungbi/claude-tmux-session) | `claude-tmux ls` 및 명명된 tmux 세션 제공 |
| tmux | 터미널 멀티플렉서 |

> **참고:** 세션은 [claude-tmux-session](https://github.com/kungbi/claude-tmux-session)이 제공하는 `claude_` tmux 세션 이름으로 식별됩니다. 발신자와 수신자 세션 모두 해당 명명 체계로 실행 중인지 확인하세요. 세션 이름은 반드시 `^claude_[a-zA-Z0-9_-]+$` 정규식과 일치해야 하며, 그렇지 않은 이름에 대해서는 명령이 실행을 거부합니다.

> **수신자 권한:** 수신자 세션은 위임받은 작업을 자체 Claude Code 인스턴스에서 실행합니다. 위임할 작업 종류에 필요한 도구 권한(`Bash`, `Read`, `Write`, `Edit` 등)이 미리 승인되어 있어야 하며, 그렇지 않으면 수신자가 도구 호출마다 사람의 승인을 기다리며 멈춥니다. 또한 수신자는 IPC 작업을 실행하기 전에 항상 사용자에게 명시적인 승인을 요청합니다 — 자동 실행은 의도적으로 지원하지 않습니다.

---

## Contributing

이슈와 PR 환영합니다. 버그 리포트나 기능 제안은 [Issues](https://github.com/kungbi/claude-ipc/issues)에 남겨주세요.

## License

MIT — [LICENSE](LICENSE) 참조.

---

<div align="center">

**세션 전환은 그만. 위임하고 코딩에 집중하세요.**

</div>
