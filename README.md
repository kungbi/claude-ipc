# claude-ipc

Claude Code session-to-session IPC plugin for [claude-tmux-session](https://github.com/kungbi/claude-tmux-session).

Send tasks between Claude Code sessions running in different tmux windows and get results back — no OMC dependency, just files and tmux.

---

## How it works

```
Session A  →  /ipc-send  →  picks target session  →  writes task file  →  notifies B
Session B  →  /ipc-work  →  processes task         →  writes result    →  notifies A
Session A  →  /ipc-recv  →  reads result
```

Task files are stored in `~/.claude/ipc/` as JSON. Sessions are identified by their `claude_` tmux session names from `claude-tmux-session`.

## Requirements

- [claude-tmux-session](https://github.com/kungbi/claude-tmux-session)
- [Claude Code](https://claude.ai/code)
- tmux

## Installation

```zsh
git clone https://github.com/kungbi/claude-ipc.git ~/claude-ipc
cd ~/claude-ipc
chmod +x install.sh uninstall.sh
./install.sh
```

## Commands

| Command | Description |
|---------|-------------|
| `/ipc-send` | Select a session and send a task to it |
| `/ipc-work` | Process pending tasks sent to this session |
| `/ipc-recv` | Receive and display results |

## Message format

```json
{
  "id": "1745123456789-abc123",
  "from": "claude_3f0fe706_...",
  "to": "claude_7a3b8fbb_...",
  "task": "Summarize the logs in ~/app/logs/error.log",
  "status": "done",
  "created_at": "2026-04-26T01:00:00Z",
  "result": "Found 3 critical errors...",
  "completed_at": "2026-04-26T01:00:45Z"
}
```

## Uninstall

```zsh
cd ~/claude-ipc
./uninstall.sh
```
