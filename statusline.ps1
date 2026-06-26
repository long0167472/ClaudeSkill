# ChiaSeGPU Statusline Script for Claude Code (Windows PowerShell 5.1+)

$ErrorActionPreference = "SilentlyContinue"

$TRACKING_URL = "https://api.vilao.ai/v1/tracking"
$API_KEY = 'sk-04f492bed36533b8e418a25276404ebbde3ae7c6de2a97226e1d2e28e11fc3ea'

# ESC character compatible with PowerShell 5.1+ (`e only works in PS 7+)
$ESC = [char]27

$CacheDir = Join-Path $env:TEMP "chiasegpu-statusline"
$CacheFile = Join-Path $CacheDir "tracking_cache.json"
$CacheTTL = 30

if (-not (Test-Path $CacheDir)) {
    New-Item -ItemType Directory -Path $CacheDir -Force | Out-Null
}

$InputJson = ""
if ([Console]::IsInputRedirected) {
    try { $InputJson = [Console]::In.ReadToEnd() } catch {}
}

function Parse-Context {
    param([string]$Json)
    $script:CWD = ""
    $script:Model = "unknown"
    $script:ModelId = ""
    $script:ConversationTokens = 0
    $script:MaxTokens = 200000
    $script:UsedPercentage = 0
    $script:LinesAdded = 0
    $script:LinesRemoved = 0
    $script:GitNumFiles = 0
    $script:GitBranch = ""
    if ([string]::IsNullOrEmpty($Json)) { return }
    try {
        $ctx = $Json | ConvertFrom-Json
        if ($ctx.cwd) { $script:CWD = $ctx.cwd }
        if ($ctx.gitNumStagedOrUnstagedFilesChanged) { $script:GitNumFiles = [int]$ctx.gitNumStagedOrUnstagedFilesChanged }
        if ($ctx.model.display_name) { $script:Model = $ctx.model.display_name }
        if ($ctx.model.id) { $script:ModelId = $ctx.model.id }
        # context_window contains current_usage and context_window_size
        $cw = $ctx.context_window
        if ($cw) {
            $cu = $cw.current_usage
            if ($cu) {
                $inputTok = if ($cu.input_tokens) { [int64]$cu.input_tokens } else { 0 }
                $cacheCreate = if ($cu.cache_creation_input_tokens) { [int64]$cu.cache_creation_input_tokens } else { 0 }
                $cacheRead = if ($cu.cache_read_input_tokens) { [int64]$cu.cache_read_input_tokens } else { 0 }
                $script:ConversationTokens = $inputTok + $cacheCreate + $cacheRead
                if ($cu.output_tokens) { $script:OutputTokens = [int64]$cu.output_tokens }
            }
            if ($cw.context_window_size) { $script:MaxTokens = [int64]$cw.context_window_size }
            if ($cw.used_percentage) { $script:UsedPercentage = [int]$cw.used_percentage }
        }
        if ($ctx.cost.total_lines_added) { $script:LinesAdded = [int]$ctx.cost.total_lines_added }
        if ($ctx.cost.total_lines_removed) { $script:LinesRemoved = [int]$ctx.cost.total_lines_removed }
        if ($script:CWD -and (Test-Path $script:CWD) -and (Get-Command git -ErrorAction SilentlyContinue)) {
            $branch = git -C $script:CWD branch --show-current 2>$null
            if ($branch) { $script:GitBranch = $branch.Trim() }
        }
    } catch {}
}

function Shorten-Path {
    param([string]$Path)
    $home = $env:USERPROFILE
    if ($Path.StartsWith($home)) { $Path = "~" + $Path.Substring($home.Length) }
    if ($Path.Length -gt 40) {
        $parts = $Path -split '[/\\]'
        if ($parts.Count -ge 2) { $Path = $parts[-2] + "/" + $parts[-1] }
    }
    return $Path
}

function Format-Model {
    param([string]$Model)
    if ($Model -match '(?i)(opus|sonnet|haiku)') {
        $tier = $Matches[1]
        $tier = $tier.Substring(0,1).ToUpper() + $tier.Substring(1).ToLower()
        if ($Model -match '(\d+[\.\-]\d+)') {
            $version = $Matches[1] -replace '-','.'
            return "${tier}-${version}"
        }
        return $tier
    }
    if ($Model.Length -gt 18) { return $Model.Substring(0, 18) }
    return $Model
}

function Format-Tokens {
    param([int64]$Num)
    if ($Num -ge 1000000) { return "{0:F1}M" -f ($Num / 1000000) }
    elseif ($Num -ge 1000) { return "{0}k" -f [math]::Floor($Num / 1000) }
    return "$Num"
}

function Format-VND {
    param([double]$Num)
    $intVal = [math]::Round($Num)
    $str = $intVal.ToString()
    $result = ""
    $count = 0
    for ($i = $str.Length - 1; $i -ge 0; $i--) {
        if ($count -gt 0 -and $count % 3 -eq 0) { $result = "." + $result }
        $result = $str[$i] + $result
        $count++
    }
    return $result
}

function Get-Tracking {
    $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    if (Test-Path $CacheFile) {
        $cacheTime = (Get-Item $CacheFile).LastWriteTimeUtc
        $cacheEpoch = [DateTimeOffset]::new($cacheTime).ToUnixTimeSeconds()
        $age = $now - $cacheEpoch
        if ($age -lt $CacheTTL) { return Get-Content $CacheFile -Raw }
    }
    if (-not [string]::IsNullOrEmpty($TRACKING_URL) -and -not [string]::IsNullOrEmpty($API_KEY)) {
        try {
            $headers = @{ "Authorization" = "Bearer $API_KEY" }
            $response = Invoke-RestMethod -Uri $TRACKING_URL -Headers $headers -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
            $jsonStr = $response | ConvertTo-Json -Depth 5 -Compress
            [System.IO.File]::WriteAllText($CacheFile, $jsonStr)
            return $jsonStr
        } catch {}
    }
    if (Test-Path $CacheFile) { return Get-Content $CacheFile -Raw }
    return ""
}

function Progress-Bar {
    param([int64]$Current, [int64]$Max)
    $width = 5
    if ($Max -eq 0) { return "$($ESC)[90m.....$($ESC)[0m" }
    $pct = [math]::Floor($Current * 100 / $Max)
    $filled = [math]::Floor($pct * $width / 100)
    $empty = $width - $filled
    $bar = ""
    for ($i = 0; $i -lt $filled; $i++) { $bar += "$($ESC)[32m#$($ESC)[0m" }
    for ($i = 0; $i -lt $empty; $i++) { $bar += "$($ESC)[90m.$($ESC)[0m" }
    return $bar
}

function Main {
    Parse-Context $InputJson
    $W = "$($ESC)[97m"; $G = "$($ESC)[32m"; $Y = "$($ESC)[33m"; $R = "$($ESC)[31m"; $C = "$($ESC)[36m"; $DM = "$($ESC)[90m"; $D = "$($ESC)[0m"

    $line1 = ""
    $shortCwd = if ($script:CWD) { Shorten-Path $script:CWD } else { Shorten-Path (Get-Location).Path }
    $line1 += "${C}${shortCwd}${D}"
    if ($script:GitBranch) {
        $line1 += "  ${DM}@${D} ${W}$($script:GitBranch)${D}"
        if ($script:GitNumFiles -gt 0) { $line1 += " ${Y}($($script:GitNumFiles))${D}" }
    }
    if ($script:LinesAdded -gt 0 -or $script:LinesRemoved -gt 0) {
        $line1 += "  ${G}+$($script:LinesAdded)${D} ${R}-$($script:LinesRemoved)${D}"
    }

    $line2 = ""
    # Use used_percentage from Claude Code if available, otherwise calculate
    $ctxPct = $script:UsedPercentage
    if ($ctxPct -eq 0 -and $script:MaxTokens -gt 0 -and $script:ConversationTokens -gt 0) {
        $ctxPct = [math]::Floor($script:ConversationTokens * 100 / $script:MaxTokens)
    }
    $ctxBar = Progress-Bar $ctxPct 100
    $line2 += "$ctxBar ${W}${ctxPct}%${D}"

    $modelDisplay = Format-Model $script:Model
    $line2 += " ${DM}|${D} ${W}${modelDisplay}${D}"

    $trackingData = Get-Tracking
    if (-not [string]::IsNullOrEmpty($trackingData)) {
        try {
            $tracking = $trackingData | ConvertFrom-Json
            $balance = if ($tracking.balance) { [double]$tracking.balance } else { 0 }
            if ($balance -gt 0) {
                $balFmt = Format-VND $balance
                $line2 += " ${DM}|${D} ${G}${balFmt}d${D}"
            }
            $lastTokens = if ($tracking.last_request.total_tokens) { [int64]$tracking.last_request.total_tokens } else { 0 }
            $lastCost = if ($tracking.last_request.total_cost) { [double]$tracking.last_request.total_cost } else { 0 }
            if ($lastTokens -gt 0) {
                $lastTokFmt = Format-Tokens $lastTokens
                $lastCostFmt = Format-VND $lastCost
                $line2 += " ${DM}|${D} ${DM}Cost:${D} ${W}${lastTokFmt} tokens${D} ${Y}${lastCostFmt}d${D}"
            }
        } catch {}
    }

    Write-Output $line1
    Write-Output $line2
}

Main