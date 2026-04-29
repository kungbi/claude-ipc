Send a task to another Claude Code session and wait for the result.

## Steps

1. Get the current tmux session name:
   ```bash
   tmux display-message -p '#S'
   ```
   Store this as the current session name. Validate it matches the regex `^claude_[a-zA-Z0-9_-]+$` before using it in any shell command. If it does not match, abort and tell the user the current session is not a valid `claude_*` session.

2. List available Claude sessions (excluding current):
   ```bash
   claude-tmux ls
   ```
   Show the output to the user and ask which session to send to (by index number).

3. Map the selected index to the actual session name by parsing `claude-tmux ls` output. The format is:
   ```
   [1] claude_xxx_yyy_zzz (running, Xm Ys elapsed)
   ```
   Extract the session name (e.g. `claude_xxx_yyy_zzz`). Validate the extracted target session name matches the regex `^claude_[a-zA-Z0-9_-]+$`. If it does not match, abort.

4. Verify the target session is alive before doing anything else. Run:
   ```bash
   tmux has-session -t "<target-session>" 2>/dev/null || { echo "Session not found"; exit 1; }
   ```
   If the session is not alive, tell the user "Target session '<target-session>' is not running. Aborting." and stop.

5. Ask the user: "What task should I send to that session?"

6. Generate the task `id` using:
   ```bash
   echo "$(date +%s%3N)-$(openssl rand -hex 4)"
   ```
   The `id` MUST match the regex `^[0-9]+-[a-f0-9]{8}$` (millisecond epoch timestamp, a hyphen, then 8 lowercase hex characters). Capture the same ISO timestamp (e.g. `date -u +%Y-%m-%dT%H:%M:%SZ`) once and use it for both `created_at` and the timestamp portion of the `id` (i.e. they describe the same moment).

7. Create the IPC inbox directory and write the task file. Always quote `<target-session>` and the file path in shell commands:
   ```bash
   mkdir -p "$HOME/.claude/ipc/inbox/<target-session>"
   ```
   Write a JSON file to `"$HOME/.claude/ipc/inbox/<target-session>/<id>.json"`:
   ```json
   {
     "id": "<id>",
     "from": "<current-session>",
     "to": "<target-session>",
     "task": "<task description>",
     "status": "pending",
     "created_at": "<ISO timestamp>",
     "result": null,
     "completed_at": null
   }
   ```

8. Verify the inbox file actually landed on disk before sending the tmux notification:
   ```bash
   test -f "$HOME/.claude/ipc/inbox/<target-session>/<id>.json" || { echo "Failed to write inbox file"; exit 1; }
   ```
   If the check fails, tell the user the write failed and stop.

9. Also write a copy of the task to the sender's `sent/` folder so we can correlate results back later:
   ```bash
   mkdir -p "$HOME/.claude/ipc/sent/<current-session>"
   cp -- "$HOME/.claude/ipc/inbox/<target-session>/<id>.json" "$HOME/.claude/ipc/sent/<current-session>/<id>.json"
   ```

10. Notify the target session via tmux. Always quote the target session name. Use `C-c` first to clear any partial input, then send the slash command literally with `-l`:
    ```bash
    tmux send-keys -t "<target-session>" "" C-c
    tmux send-keys -t "<target-session>" -l "/claude-ipc:work"
    tmux send-keys -t "<target-session>" Enter
    ```

11. Tell the user: "Task sent (id=<id>). Run /claude-ipc:recv to check for the result when ready."
