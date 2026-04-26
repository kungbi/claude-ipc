#!/usr/bin/env zsh

COMMANDS_DIR="$HOME/.claude/commands"
PLUGIN_DIR="$(cd "$(dirname "$0")" && pwd)/commands"

echo "Installing claude-ipc commands..."

mkdir -p "$COMMANDS_DIR"

for cmd in ipc-send ipc-work ipc-recv; do
  src="$PLUGIN_DIR/$cmd.md"
  dst="$COMMANDS_DIR/$cmd.md"

  if [[ -L "$dst" ]]; then
    rm "$dst"
  fi

  ln -s "$src" "$dst"
  echo "  linked: $cmd"
done

echo ""
echo "Done. Available commands:"
echo "  /ipc-send  — send a task to another Claude session"
echo "  /ipc-work  — process incoming tasks"
echo "  /ipc-recv  — receive results"
