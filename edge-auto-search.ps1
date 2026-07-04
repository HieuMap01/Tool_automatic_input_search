param(
    [string]$QueriesPath = (Join-Path $PSScriptRoot "queries.txt"),
    [int]$MinDelaySeconds = 3,
    [int]$MaxDelaySeconds = 6,
    [int]$MinTypingDelayMilliseconds = 120,
    [int]$MaxTypingDelayMilliseconds = 200,
    [ValidateSet("Bing", "Google", "DuckDuckGo")]
    [string]$SearchEngine = "Bing",
    [switch]$OpenDirectUrl,
    [switch]$PasteInstantly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Get-EdgePath {
    $candidates = @(
        (Join-Path ${env:ProgramFiles(x86)} "Microsoft\Edge\Application\msedge.exe"),
        (Join-Path $env:ProgramFiles "Microsoft\Edge\Application\msedge.exe"),
        (Join-Path $env:LOCALAPPDATA "Microsoft\Edge\Application\msedge.exe")
    )

    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return $candidate
        }
    }

    return "msedge.exe"
}

function Get-SearchUrl {
    param([Parameter(Mandatory)] [string]$Query)

    $encoded = [System.Uri]::EscapeDataString($Query)

    switch ($SearchEngine) {
        "Google" { return "https://www.google.com/search?q=$encoded" }
        "DuckDuckGo" { return "https://duckduckgo.com/?q=$encoded" }
        default { return "https://www.bing.com/search?q=$encoded" }
    }
}

function Send-TextSlow {
    param([Parameter(Mandatory)] [string]$Text)

    foreach ($character in $Text.ToCharArray()) {
        $typingDelay = Get-Random -Minimum $MinTypingDelayMilliseconds -Maximum ($MaxTypingDelayMilliseconds + 1)
        [System.Windows.Forms.SendKeys]::SendWait([string]$character)
        Start-Sleep -Milliseconds $typingDelay
    }
}

if (-not (Test-Path -LiteralPath $QueriesPath)) {
    throw "Query file not found: $QueriesPath"
}

$queries = Get-Content -LiteralPath $QueriesPath |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith("#") }

if (-not $queries) {
    throw "No queries found in: $QueriesPath"
}

if ($MinDelaySeconds -gt $MaxDelaySeconds) {
    throw "MinDelaySeconds must be less than or equal to MaxDelaySeconds."
}

if ($MinTypingDelayMilliseconds -gt $MaxTypingDelayMilliseconds) {
    throw "MinTypingDelayMilliseconds must be less than or equal to MaxTypingDelayMilliseconds."
}

$edgePath = Get-EdgePath

Write-Host "Edge: $edgePath"
Write-Host "Queries: $($queries.Count)"
Write-Host "Search engine: $SearchEngine"

if ($OpenDirectUrl) {
    foreach ($query in $queries) {
        $url = Get-SearchUrl -Query $query
        Write-Host "Searching: $query"
        Start-Process -FilePath $edgePath -ArgumentList $url
        $delay = Get-Random -Minimum $MinDelaySeconds -Maximum ($MaxDelaySeconds + 1)
        Start-Sleep -Seconds $delay
    }
}
else {
    Add-Type -AssemblyName System.Windows.Forms
    $shell = New-Object -ComObject WScript.Shell

    Start-Process -FilePath $edgePath
    Start-Sleep -Seconds 3

    foreach ($query in $queries) {
        $activated = $shell.AppActivate("Microsoft Edge")
        if (-not $activated) {
            Write-Warning "Could not focus Microsoft Edge. Click Edge, then rerun and do not move focus."
        }

        Write-Host "Searching: $query"
        [System.Windows.Forms.SendKeys]::SendWait("^l")
        Start-Sleep -Milliseconds 200

        if ($PasteInstantly) {
            Set-Clipboard -Value $query
            Start-Sleep -Milliseconds 200
            [System.Windows.Forms.SendKeys]::SendWait("^v")
        }
        else {
            Send-TextSlow -Text $query
        }

        Start-Sleep -Milliseconds 200
        [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
        $delay = Get-Random -Minimum $MinDelaySeconds -Maximum ($MaxDelaySeconds + 1)
        Start-Sleep -Seconds $delay
    }
}

Write-Host "Done."
