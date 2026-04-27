Process all pending IPC tasks sent to this Claude Code session.

## Steps

1. Get the current tmux session name:
   ```bash
   tmux display-message -p '#S'
   ```

2. Check for pending tasks in the inbox:
   ```bash
   ls ~/.claude/ipc/inbox/<current-session>/ 2>/dev/null
   ```
   If no files exist, tell the user "No pending IPC tasks." and stop.

3. For each JSON file found, read it and extract:
   - `id` — task identifier
   - `from` — sender session name
   - `task` — the task description

4. Tell the user: "Received IPC task from <from>: <task description>"

5. Execute the task using your tools (Bash, Read, Write, etc.) as instructed.

6. Once done, write the result back:
   ```bash
   mkdir -p ~/.claude/ipc/outbox/<from-session>
   ```
   Write result to `~/.claude/ipc/outbox/<from-session>/<same-id>.json`:
   ```json
   {
     "id": "<same id>",
     "from": "<current-session>",
     "to": "<from-session>",
     "task": "<original task>",
     "status": "done",
     "result": "<your result>",
     "completed_at": "<ISO timestamp>"
   }
   ```

7. Delete the processed inbox file:
   ```bash
   rm ~/.claude/ipc/inbox/<current-session>/<file>
   ```

8. Notify the sender:
   ```bash
   tmux send-keys -t <from-session> "" ""
   tmux send-keys -t <from-session> "/claude-ipc:recv" Enter
   ```

9. Tell the user: "Task complete. Result sent back to <from-session>."
