#!/usr/bin/env zsh

COMMANDS_DIR="$HOME/.claude/commands"

echo "Uninstalling claude-ipc commands..."

for cmd in ipc-send ipc-work ipc-recv; do
  dst="$COMMANDS_DIR/$cmd.md"
  if [[ -L "$dst" ]]; then
    rm "$dst"
    echo "  removed: $cmd"
  fi
done

echo "Done."
