# Claude Code Toolkit

Claude Code 自定义工具集：statusline、hooks、skills 等。

## 目录结构

```
claude-code-toolkit/
├── statusline/           # 状态栏脚本
│   └── statusline.ps1    # 显示 ZenMux 配额 + 上下文使用量
├── hooks/                # 钩子脚本
│   └── windows-notification.ps1  # Windows 通知
├── skills/               # 自定义技能
│   ├── code-quality/     # 代码质量检查
│   ├── e2e-validator/    # E2E 浏览器验证
│   └── xmind-exporter/   # XMind 导出
└── commands/             # 自定义命令
    └── commit.md         # Git commit 辅助
```

## 快速安装

```powershell
# 克隆仓库
git clone https://github.com/你的用户名/claude-code-toolkit.git

# 运行安装脚本
./install.ps1
```

## 手动安装

### 1. Statusline

在 `~/.claude/settings.json` 中添加：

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

将 `skills/` 目录复制到 `~/.claude/skills/`：

```powershell
Copy-Item -Recurse ./skills/* ~/.claude/skills/
```

## 功能说明

### Statusline (ZenMux)

显示：
- 当前项目目录名
- 上下文 token 使用量
- ZenMux 5小时配额使用率和重置时间
- ZenMux 7天配额使用率和重置时间

需要设置环境变量 `ZENMUX_MANAGEMENT_API_KEY`。

### Windows Notification Hook

在任务完成或需要权限审批时发送 Windows 系统通知。

### Skills

| Skill | 说明 |
|-------|------|
| code-quality | 运行 TypeScript 构建和测试，自动验证代码质量 |
| e2e-validator | 使用 Playwright 进行 E2E 浏览器验证 |
| xmind-exporter | 将结构化内容导出为 XMind 思维导图文件 |

## 自定义

你可以根据需要修改这些脚本，例如：

- `statusline.ps1`: 更改显示格式、添加其他 API 配额
- `windows-notification.ps1`: 自定义通知样式
- `skills/*/SKILL.md`: 调整技能行为

## License

MIT
