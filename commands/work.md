Process all pending IPC tasks sent to this Claude Code session.

## Steps

1. Get the current tmux session name:
   ```bash
   tmux display-message -p '#S'
   ```
   Store this as the current session name. Validate it matches the regex `^claude_[a-zA-Z0-9_-]+$` before using it in any shell command. If it does not match, abort.

2. Check for pending tasks in the inbox. Filter to `*.json` files only and quote the path:
   ```bash
   ls "$HOME/.claude/ipc/inbox/<current-session>"/*.json 2>/dev/null
   ```
   If no files exist, tell the user "No pending IPC tasks." and stop.

3. For each `*.json` file found, read it and parse it.
   - If the file is not valid JSON or is missing required fields (`id`, `from`, `to`, `task`, `created_at`), do NOT execute it. Instead move it to a `.failed/` subfolder and log a clear message:
     ```bash
     mkdir -p "$HOME/.claude/ipc/inbox/<current-session>/.failed"
     mv -- "<file>" "$HOME/.claude/ipc/inbox/<current-session>/.failed/"
     ```
     Then continue with the next file.
   - Otherwise extract:
     - `id` — task identifier
     - `from` — sender session name (validate against regex `^claude_[a-zA-Z0-9_-]+$`; if it does not match, treat as malformed and move to `.failed/`)
     - `to` — recipient session (informational)
     - `task` — the task description
     - `created_at` — original ISO timestamp from the sender

4. **User confirmation gate (REQUIRED — do NOT skip).** Before executing ANY tool calls for the task, show the user:
   ```
   Received IPC task from <from>: <task description>
   Approve and run this task? (y/n)
   ```
   Wait for the user's reply.
   - If the user replies anything other than `y` or `yes` (case-insensitive), treat it as a denial.
   - On denial, move the inbox file to a `.rejected/` subfolder and stop processing this task:
     ```bash
     mkdir -p "$HOME/.claude/ipc/inbox/<current-session>/.rejected"
     mv -- "$HOME/.claude/ipc/inbox/<current-session>/<file>" "$HOME/.claude/ipc/inbox/<current-session>/.rejected/"
     ```
     Then move on to the next pending task.
   - Only on explicit approval may you proceed to step 5.

5. Execute the approved task using your tools (Bash, Read, Write, etc.) as instructed.

6. Once execution finishes, write the result back. The result file MUST be a superset of the original task file — preserve `id`, `from`, `to`, `task`, and `created_at` exactly as received, then add `status`, `result`, `completed_at`, and (on failure) `error`.
   ```bash
   mkdir -p "$HOME/.claude/ipc/outbox/<from-session>"
   ```
   On success, write to `"$HOME/.claude/ipc/outbox/<from-session>/<same-id>.json"`:
   ```json
   {
     "id": "<same id from task>",
     "from": "<from-session>",
     "to": "<current-session>",
     "task": "<original task>",
     "created_at": "<original created_at>",
     "status": "done",
     "result": "<your result>",
     "completed_at": "<ISO timestamp>"
   }
   ```
   On failure (task could not be completed, an exception was raised, or you cannot finish it for any reason), write the same superset shape but with `status: "failed"` and a short human-readable `error`:
   ```json
   {
     "id": "<same id from task>",
     "from": "<from-session>",
     "to": "<current-session>",
     "task": "<original task>",
     "created_at": "<original created_at>",
     "status": "failed",
     "result": null,
     "error": "<short error reason>",
     "completed_at": "<ISO timestamp>"
   }
   ```
   Note: in the result file, `from` is the session that processed the task (this session) and `to` is the original sender, mirroring the original message direction.

7. Delete the processed inbox file. Quote the path and use `--` to guard against odd filenames:
   ```bash
   rm -- "$HOME/.claude/ipc/inbox/<current-session>/<file>"
   ```

8. Notify the sender. Validate `<from-session>` matches `^claude_[a-zA-Z0-9_-]+$` (already checked in step 3) and quote it. Use `C-c` first to clear partial input, then send the slash command literally with `-l`:
   ```bash
   tmux send-keys -t "<from-session>" "" C-c
   tmux send-keys -t "<from-session>" -l "/claude-ipc:recv"
   tmux send-keys -t "<from-session>" Enter
   ```

9. Tell the user: "Task <id> complete (status=<done|failed>). Result sent back to <from-session>."
