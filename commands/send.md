Send a task to another Claude Code session and wait for the result.

## Steps

1. Get the current tmux session name:
   ```bash
   tmux display-message -p '#S'
   ```

2. List available Claude sessions (excluding current):
   ```bash
   claude-tmux ls
   ```
   Show the output to the user and ask which session to send to (by index number).

3. Map the selected index to the actual session name by parsing `claude-tmux ls` output. The format is:
   ```
   [1] claude_xxx_yyy_zzz (running, Xm Ys elapsed)
   ```
   Extract the session name (e.g. `claude_xxx_yyy_zzz`).

4. Ask the user: "What task should I send to that session?"

5. Create the IPC inbox directory and write the task file:
   ```bash
   mkdir -p ~/.claude/ipc/inbox/<target-session>
   ```
   Write a JSON file to `~/.claude/ipc/inbox/<target-session>/<timestamp>.json`:
   ```json
   {
     "id": "<timestamp>-<random>",
     "from": "<current-session>",
     "to": "<target-session>",
     "task": "<task description>",
     "status": "pending",
     "created_at": "<ISO timestamp>",
     "result": null,
     "completed_at": null
   }
   ```

6. Notify the target session via tmux:
   ```bash
   tmux send-keys -t <target-session> "" ""
   tmux send-keys -t <target-session> "/claude-ipc:work" Enter
   ```

7. Tell the user: "Task sent. Run /claude-ipc:recv to check for the result when ready."
