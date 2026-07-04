param(
    [string]$QueriesPath = (Join-Path $PSScriptRoot "queries.txt"),
    [int]$DelaySeconds = 4,
    [int]$TypingDelayMilliseconds = 120,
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
        [System.Windows.Forms.SendKeys]::SendWait([string]$character)
        Start-Sleep -Milliseconds $TypingDelayMilliseconds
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

$edgePath = Get-EdgePath

Write-Host "Edge: $edgePath"
Write-Host "Queries: $($queries.Count)"
Write-Host "Search engine: $SearchEngine"

if ($OpenDirectUrl) {
    foreach ($query in $queries) {
        $url = Get-SearchUrl -Query $query
        Write-Host "Searching: $query"
        Start-Process -FilePath $edgePath -ArgumentList $url
        Start-Sleep -Seconds $DelaySeconds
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
        Start-Sleep -Seconds $DelaySeconds
    }
}

Write-Host "Done."
