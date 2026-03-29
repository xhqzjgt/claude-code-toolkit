# 安装脚本
$claudeDir = Join-Path $HOME ".claude"
$toolkitDir = $PSScriptRoot

Write-Host "Installing Claude Code Toolkit..." -ForegroundColor Cyan

# 创建 .claude 目录（如果不存在）
if (-not (Test-Path $claudeDir)) {
    New-Item -ItemType Directory -Path $claudeDir -Force | Out-Null
}

# 安装 statusline
Write-Host "  [1/4] Installing statusline..." -ForegroundColor Yellow
$statuslineDir = Join-Path $claudeDir "statusline"
if (-not (Test-Path $statuslineDir)) {
    New-Item -ItemType Directory -Path $statuslineDir -Force | Out-Null
}
Copy-Item -Path (Join-Path $toolkitDir "statusline\statusline.ps1") -Destination $statuslineDir -Force

# 安装 hooks
Write-Host "  [2/4] Installing hooks..." -ForegroundColor Yellow
$hooksDir = Join-Path $claudeDir "hooks"
if (-not (Test-Path $hooksDir)) {
    New-Item -ItemType Directory -Path $hooksDir -Force | Out-Null
}
Copy-Item -Path (Join-Path $toolkitDir "hooks\*.ps1") -Destination $hooksDir -Force

# 安装 skills
Write-Host "  [3/4] Installing skills..." -ForegroundColor Yellow
$skillsDir = Join-Path $claudeDir "skills"
if (-not (Test-Path $skillsDir)) {
    New-Item -ItemType Directory -Path $skillsDir -Force | Out-Null
}
Get-ChildItem -Path (Join-Path $toolkitDir "skills") -Directory | ForEach-Object {
    $skillName = $_.Name
    $targetDir = Join-Path $skillsDir $skillName
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }
    Copy-Item -Path (Join-Path $_.FullName "*") -Destination $targetDir -Recurse -Force
}

# 安装 commands
Write-Host "  [4/5] Installing commands..." -ForegroundColor Yellow
$commandsDir = Join-Path $claudeDir "commands"
if (-not (Test-Path $commandsDir)) {
    New-Item -ItemType Directory -Path $commandsDir -Force | Out-Null
}
Copy-Item -Path (Join-Path $toolkitDir "commands\*.md") -Destination $commandsDir -Force

# 安装 templates（不覆盖已有文件）
Write-Host "  [5/5] Installing templates..." -ForegroundColor Yellow
$templatesDir = Join-Path $claudeDir "templates"
if (-not (Test-Path $templatesDir)) {
    New-Item -ItemType Directory -Path $templatesDir -Force | Out-Null
}
Get-ChildItem -Path (Join-Path $toolkitDir "templates") -File | ForEach-Object {
    $dest = Join-Path $templatesDir $_.Name
    if (-not (Test-Path $dest)) {
        Copy-Item -Path $_.FullName -Destination $dest
    }
}

Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Add statusline config to ~/.claude/settings.json:" -ForegroundColor White
Write-Host '     "statusLine": {' -ForegroundColor Gray
Write-Host '       "type": "command",' -ForegroundColor Gray
Write-Host '       "command": "powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/statusline/statusline.ps1",' -ForegroundColor Gray
Write-Host '       "padding": 1' -ForegroundColor Gray
Write-Host '     }' -ForegroundColor Gray
Write-Host ""
Write-Host "  2. Add hooks config to ~/.claude/settings.json if needed" -ForegroundColor White
Write-Host "  3. Set ZENMUX_MANAGEMENT_API_KEY environment variable for statusline" -ForegroundColor White
Write-Host ""
