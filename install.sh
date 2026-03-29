#!/usr/bin/env bash
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
TOOLKIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing Claude Code Toolkit (5 steps)..."

mkdir -p "$CLAUDE_DIR"

# 安装 statusline
echo "  [1/4] Installing statusline..."
mkdir -p "$CLAUDE_DIR/statusline"
cp "$TOOLKIT_DIR/statusline/statusline.sh" "$CLAUDE_DIR/statusline/statusline.sh"
chmod +x "$CLAUDE_DIR/statusline/statusline.sh"

# 安装 hooks
echo "  [2/4] Installing hooks..."
mkdir -p "$CLAUDE_DIR/hooks"
for f in "$TOOLKIT_DIR/hooks/"*.sh; do
  [ -e "$f" ] || continue
  cp "$f" "$CLAUDE_DIR/hooks/"
  chmod +x "$CLAUDE_DIR/hooks/$(basename "$f")"
done

# 安装 skills
echo "  [3/4] Installing skills..."
mkdir -p "$CLAUDE_DIR/skills"
for dir in "$TOOLKIT_DIR/skills/"/*/; do
  [ -d "$dir" ] || continue
  skill_name=$(basename "$dir")
  mkdir -p "$CLAUDE_DIR/skills/$skill_name"
  cp -r "$dir"* "$CLAUDE_DIR/skills/$skill_name/"
done

# 安装 commands
echo "  [4/4] Installing commands..."
mkdir -p "$CLAUDE_DIR/commands"
for f in "$TOOLKIT_DIR/commands/"*.md; do
  [ -e "$f" ] || continue
  cp "$f" "$CLAUDE_DIR/commands/"
done

# 安装 templates（不覆盖已有文件）
echo "  [5/5] Installing templates..."
mkdir -p "$CLAUDE_DIR/templates"
for f in "$TOOLKIT_DIR/templates/"*; do
  [ -e "$f" ] || continue
  dest="$CLAUDE_DIR/templates/$(basename "$f")"
  if [ ! -f "$dest" ]; then
    cp "$f" "$dest"
  fi
done

echo ""
echo "Installation complete!"
echo ""
echo "Next steps:"
echo "  1. Add statusline config to ~/.claude/settings.json:"
echo '     "statusLine": {'
echo '       "type": "command",'
echo '       "command": "bash ~/.claude/statusline/statusline.sh",'
echo '       "padding": 1'
echo '     }'
echo ""
echo "  2. (Optional) Add notification hook to ~/.claude/settings.json:"
echo '     "hooks": { "Stop": [{ "hooks": [{ "type": "command",'
echo '       "command": "bash ~/.claude/hooks/mac-notification.sh -t '\''Claude Code'\'' -m '\''任务已完成'\''", "timeout": 10 }] }] }'
echo ""
echo "  3. (Optional) Set ZENMUX_MANAGEMENT_API_KEY for ZenMux quota display in statusline"
echo ""

# 检查是否已有 settings.json，提示用户注意
SETTINGS_FILE="$HOME/.claude/settings.json"
if [ -f "$SETTINGS_FILE" ]; then
  echo "Note: ~/.claude/settings.json already exists — merge the above config manually."
else
  echo "Tip: Create ~/.claude/settings.json and add the config above to get started."
fi
echo ""
