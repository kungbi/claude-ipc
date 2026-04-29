Receive and display results from IPC tasks sent to other sessions.

## Steps

1. Get the current tmux session name:
   ```bash
   tmux display-message -p '#S'
   ```
   Validate it matches the regex `^claude_[a-zA-Z0-9_-]+$` before using it in any shell command. If it does not match, abort.

2. Check the outbox for results. Filter to `*.json` files only and quote the path:
   ```bash
   ls "$HOME/.claude/ipc/outbox/<current-session>"/*.json 2>/dev/null
   ```
   If no files exist, tell the user "No IPC results available yet." and stop.

3. For each `*.json` result file found, read and parse it.
   - If the file is not valid JSON or is missing required fields (`id`, `from`, `task`, `status`, `completed_at`), move it to a `.failed/` subfolder and log a message:
     ```bash
     mkdir -p "$HOME/.claude/ipc/outbox/<current-session>/.failed"
     mv -- "<file>" "$HOME/.claude/ipc/outbox/<current-session>/.failed/"
     ```
     Then continue.
   - Otherwise display:
     - `id` — task identifier (so the user can correlate with the original `sent/` log)
     - `from` — which session processed it
     - `task` — the original task
     - `status` — `done` or `failed`
     - `result` — the result content (on `done`)
     - `error` — the error reason (on `failed`)
     - `completed_at` — when it was completed

4. Present the results clearly to the user so they can act on them. Surface failed tasks distinctly so the user notices.

5. Ask the user: "Delete these result files? (y/n)"
   If yes, for each result file. Quote paths and use `--` for safety:
   ```bash
   rm -- "$HOME/.claude/ipc/outbox/<current-session>/<file>"
   ```
