$ErrorActionPreference = "SilentlyContinue"

function Read-Cache {
  param(
    [string]$Path,
    [int]$TtlSeconds = 30,
    [switch]$AllowStale
  )

  if (-not (Test-Path $Path)) {
    return $null
  }

  try {
    $raw = Get-Content -Raw -Path $Path | ConvertFrom-Json
    $ts = [datetime]$raw.timestamp
    if (((Get-Date) - $ts).TotalSeconds -lt $TtlSeconds) {
      return $raw.data
    }

    if ($AllowStale) {
      return $raw.data
    }
  } catch {}

  return $null
}

function Write-Cache {
  param(
    [string]$Path,
    [object]$Data
  )

  try {
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path $dir)) {
      New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    @{
      timestamp = (Get-Date).ToString("o")
      data = $Data
    } | ConvertTo-Json -Depth 10 | Set-Content -Path $Path -Encoding UTF8
  } catch {}
}

function Get-Num {
  param([object]$Value)

  if ($null -eq $Value -or $Value -eq '') {
    return 0
  }

  return [double]$Value
}

function Format-K {
  param([double]$Value)

  if ($Value -ge 1000) {
    return ('{0:N0}K' -f ($Value / 1000))
  }

  return ('{0:N0}' -f $Value)
}

function Format-Pct {
  param([object]$Used, [object]$Max)

  if ($null -eq $Used -or $null -eq $Max) {
    return '--'
  }

  $maxValue = [double]$Max
  if ($maxValue -le 0) {
    return '--'
  }

  return ('{0:N0}%' -f (([double]$Used / $maxValue) * 100))
}

function Format-ResetTime {
  param(
    [object]$Value,
    [string]$Pattern = 'MM-dd HH:mm'
  )

  if ($null -eq $Value -or $Value -eq '') {
    return '--'
  }

  try {
    return ([datetime]$Value).ToLocalTime().ToString($Pattern)
  } catch {
    return '--'
  }
}

$stdinRaw = [Console]::In.ReadToEnd()
$ctx = $null
try {
  $ctx = $stdinRaw | ConvertFrom-Json
} catch {
  $ctx = $null
}

$currentDir = $ctx.workspace.current_dir
if (-not $currentDir) {
  $currentDir = $ctx.cwd
}
$dirName = if ($currentDir) { Split-Path $currentDir -Leaf } else { 'unknown' }

# Git branch
$branch = $null
try {
  $gitResult = & git -C ($currentDir ?? (Get-Location).Path) rev-parse --abbrev-ref HEAD 2>$null
  if ($LASTEXITCODE -eq 0 -and $gitResult -and $gitResult -ne 'HEAD') {
    $branch = $gitResult.Trim()
  } elseif ($LASTEXITCODE -eq 0) {
    # detached HEAD: show short hash
    $hashResult = & git -C ($currentDir ?? (Get-Location).Path) rev-parse --short HEAD 2>$null
    if ($LASTEXITCODE -eq 0 -and $hashResult) { $branch = $hashResult.Trim() }
  }
} catch {}
$dirLabel = if ($branch) { "$dirName ($branch)" } else { $dirName }

$usedTokens = 0
if ($ctx.context_window) {
  $usage = $ctx.context_window.current_usage
  if ($usage) {
    $usedTokens =
      (Get-Num $usage.input_tokens) +
      (Get-Num $usage.output_tokens) +
      (Get-Num $usage.cache_creation_input_tokens) +
      (Get-Num $usage.cache_read_input_tokens)
  }

  if ($usedTokens -le 0) {
    $usedTokens = (Get-Num $ctx.context_window.total_input_tokens) + (Get-Num $ctx.context_window.total_output_tokens)
  }
}

$ctxText = Format-K $usedTokens

$cacheFile = Join-Path $HOME '.claude/statusline-zenmux-cache.json'
$subscription = Read-Cache -Path $cacheFile -TtlSeconds 30

if (-not $subscription) {
  $apiKey = $env:ZENMUX_MANAGEMENT_API_KEY
  if ($apiKey) {
    try {
      $resp = Invoke-RestMethod -Method Get -Uri 'https://zenmux.ai/api/v1/management/subscription/detail' -Headers @{ Authorization = "Bearer $apiKey" }
      if ($resp.success -and $resp.data) {
        $subscription = $resp.data
        Write-Cache -Path $cacheFile -Data $subscription
      }
    } catch {}
  }

  if (-not $subscription) {
    $subscription = Read-Cache -Path $cacheFile -TtlSeconds 30 -AllowStale
  }
}

$q5Text = '--'
$q5Reset = '--'
$q7Text = '--'
$q7Reset = '--'

if ($subscription) {
  $q5 = $subscription.quota_5_hour
  $q7 = $subscription.quota_7_day

  $q5Text = Format-Pct $q5.used_flows $q5.max_flows
  $q5Reset = Format-ResetTime -Value $q5.resets_at -Pattern 'HH:mm'
  $q7Text = Format-Pct $q7.used_flows $q7.max_flows
  $q7Reset = Format-ResetTime -Value $q7.resets_at -Pattern 'MM-dd HH:mm'
}

Write-Output ("{0} | ctx {1} | 5h {2} @{3} | 7d {4} @{5}" -f $dirLabel, $ctxText, $q5Text, $q5Reset, $q7Text, $q7Reset)
