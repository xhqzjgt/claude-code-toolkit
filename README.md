# Claude Code Toolkit

Claude Code 自定义工具集：statusline、hooks、skills 等。支持 **macOS / Linux** 和 **Windows**。

## 目录结构

```
claude-code-toolkit/
├── statusline/
│   ├── statusline.sh     # 状态栏脚本（macOS/Linux）
│   └── statusline.ps1    # 状态栏脚本（Windows）
├── hooks/
│   ├── mac-notification.sh        # macOS 通知
│   └── windows-notification.ps1   # Windows 通知
├── skills/
│   ├── code-quality/     # 代码质量检查
│   ├── e2e-validator/    # E2E 浏览器验证
│   └── xmind-exporter/   # XMind 导出
├── commands/
│   └── commit.md         # Git commit 辅助
├── templates/
│   └── CLAUDE.md         # 项目 CLAUDE.md 起始模板
├── install.sh            # 安装脚本（macOS/Linux）
└── install.ps1           # 安装脚本（Windows）
```

## 快速安装

### macOS / Linux

```bash
git clone https://github.com/xhqzjgt/claude-code-toolkit.git
cd claude-code-toolkit
chmod +x install.sh
./install.sh
```

### Windows

```powershell
git clone https://github.com/xhqzjgt/claude-code-toolkit.git
cd claude-code-toolkit
./install.ps1
```

## 手动安装

### 1. Statusline

#### macOS / Linux

在 `~/.claude/settings.json` 中添加：

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline/statusline.sh",
    "padding": 1
  }
}
```

#### Windows

```json
{
  "statusLine": {
    "type": "command",
    "command": "powershell -NoProfile -ExecutionPolicy Bypass -File C:/path/to/claude-code-toolkit/statusline/statusline.ps1",
    "padding": 1
  }
}
```

### 2. Hooks

#### macOS / Linux

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/mac-notification.sh -t 'Claude Code' -m '任务已完成'",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
```

#### Windows

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "powershell.exe -ExecutionPolicy Bypass -File \"C:/path/to/claude-code-toolkit/hooks/windows-notification.ps1\" -Title \"Claude Code\" -Message \"任务已完成\"",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
```

### 3. Skills

#### macOS / Linux

```bash
cp -r ./skills/* ~/.claude/skills/
```

#### Windows

```powershell
Copy-Item -Recurse ./skills/* ~/.claude/skills/
```

## 功能说明

### Statusline

显示：
- 当前项目目录名 + Git 分支名（如 `my-app (feat/auth)`）
- 上下文 token 使用量
- ZenMux 5小时配额使用率和重置时间（可选）
- ZenMux 7天配额使用率和重置时间（可选）

ZenMux 配额显示为**可选功能**，需要设置环境变量 `ZENMUX_MANAGEMENT_API_KEY`。未设置时，配额字段显示为 `--`，其余信息正常展示。

**macOS 依赖：** `python3`（系统自带，无其他依赖）。可选安装 `terminal-notifier` 支持更丰富的通知样式：

```bash
brew install terminal-notifier
```

### macOS Notification Hook

在任务完成时发送 macOS 系统通知，优先使用 `terminal-notifier`，回退到 `osascript`（无需额外安装）。

### Windows Notification Hook

在任务完成或需要权限审批时发送 Windows 系统通知。

### Skills

| Skill | 说明 |
|-------|------|
| code-quality | 运行构建和测试，自动验证代码质量（通用，自动检测包管理器） |
| e2e-validator | 使用 Playwright 进行 E2E 浏览器验证 |
| xmind-exporter | 将结构化内容导出为 XMind 思维导图文件 |

### CLAUDE.md 项目模板

安装后模板位于 `~/.claude/templates/CLAUDE.md`，使用方式：

```bash
cp ~/.claude/templates/CLAUDE.md /path/to/your/project/CLAUDE.md
```

然后按项目实际情况填写技术栈、目录结构、代码规范、禁止事项等内容。Claude Code 会在每次对话开始时自动读取项目根目录的 `CLAUDE.md`。

## 自定义

你可以根据需要修改这些脚本，例如：

- `statusline.sh` / `statusline.ps1`: 更改显示格式、添加其他 API 配额
- `mac-notification.sh` / `windows-notification.ps1`: 自定义通知样式
- `skills/*/SKILL.md`: 调整技能行为

## License

MIT
