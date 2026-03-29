#!/usr/bin/env bash
# macOS 系统通知脚本
# 用法: ./mac-notification.sh [-t "标题"] [-m "消息"]

TITLE="Claude Code"
MESSAGE="Notification"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--title)   TITLE="$2";   shift 2 ;;
    -m|--message) MESSAGE="$2"; shift 2 ;;
    *)            shift ;;
  esac
done

# 优先使用 terminal-notifier（支持更丰富的样式）
if command -v terminal-notifier &>/dev/null; then
  terminal-notifier -title "$TITLE" -message "$MESSAGE" -sound default 2>/dev/null
  exit 0
fi

# 回退到 osascript（通过 argv 传参，避免特殊字符注入）
osascript \
  -e 'on run argv' \
  -e 'display notification (item 2 of argv) with title (item 1 of argv) sound name "Glass"' \
  -e 'end run' \
  -- "$TITLE" "$MESSAGE" 2>/dev/null
