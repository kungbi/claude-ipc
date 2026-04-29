Clean up old claude-ipc files (sent log and outbox) older than 7 days.

## Steps

1. Confirm the cleanup root exists. The command MUST only ever touch paths inside `$HOME/.claude/ipc/`:
   ```bash
   test -d "$HOME/.claude/ipc" || { echo "No claude-ipc directory found, nothing to clean."; exit 0; }
   ```

2. Count and list candidate files in the `sent/` and `outbox/` trees that are older than 7 days. Do NOT touch `inbox/` (those are pending or rejected/failed tasks the user may still want to inspect manually).
   ```bash
   find "$HOME/.claude/ipc/sent" "$HOME/.claude/ipc/outbox" \
     -type f -name '*.json' -mtime +7 2>/dev/null
   ```
   Show the user the full list of files that would be deleted and the total count.

3. Ask the user: "Delete these <N> file(s)? (y/n)"
   - If the user replies anything other than `y` or `yes` (case-insensitive), tell them "Cancelled, nothing deleted." and stop.

4. On confirmation, delete the files. Restrict the path safety check again — the command MUST refuse to run if either root path resolves outside `$HOME/.claude/ipc/`:
   ```bash
   find "$HOME/.claude/ipc/sent" "$HOME/.claude/ipc/outbox" \
     -type f -name '*.json' -mtime +7 -print -delete 2>/dev/null
   ```

5. Optionally prune now-empty session subdirectories under `sent/` and `outbox/`:
   ```bash
   find "$HOME/.claude/ipc/sent" "$HOME/.claude/ipc/outbox" \
     -mindepth 1 -type d -empty -delete 2>/dev/null
   ```

6. Tell the user: "Cleaned up <N> old file(s) from claude-ipc."
