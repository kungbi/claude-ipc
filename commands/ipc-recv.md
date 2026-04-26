Receive and display results from IPC tasks sent to other sessions.

## Steps

1. Get the current tmux session name:
   ```bash
   tmux display-message -p '#S'
   ```

2. Check the outbox for results:
   ```bash
   ls ~/.claude/ipc/outbox/<current-session>/ 2>/dev/null
   ```
   If no files exist, tell the user "No IPC results available yet." and stop.

3. For each JSON result file found, read and display:
   - `from` — which session processed it
   - `task` — the original task
   - `result` — the result content
   - `completed_at` — when it was completed

4. Present the results clearly to the user so they can act on them.

5. Ask the user: "Delete these result files? (y/n)"
   If yes:
   ```bash
   rm ~/.claude/ipc/outbox/<current-session>/<file>
   ```
