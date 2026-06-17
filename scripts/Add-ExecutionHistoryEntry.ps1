# Appends a standardized execution entry to docs/18-execution-history.md.
# Use this after no-VM, 1-VM, 2-VM, or full-lab runs.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("No-VM", "1-VM", "2-VM", "Full Lab")]
    [string]$Mode,

    [Parameter(Mandatory = $true)]
    [string]$SessionLabel,

    [Parameter(Mandatory = $true)]
    [string]$Command,

    [Parameter(Mandatory = $true)]
    [ValidateSet("Success", "Failure")]
    [string]$Result,

    [Parameter(Mandatory = $true)]
    [int]$ExitCode,

    [Parameter()]
    [string[]]$Artifacts = @(),

    [Parameter()]
    [string[]]$Notes = @()
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot
$historyPath = Join-Path $projectRoot "docs\18-execution-history.md"

if (-not (Test-Path $historyPath)) {
    @(
        "# 18 - Execution History (Append-Only)",
        "",
        "Use this file to record every execution session (no-VM, 1-VM, 2-VM, or full lab).",
        "Do not delete old entries; add new entries at the bottom.",
        "",
        "---",
        ""
    ) | Set-Content -Path $historyPath -Encoding UTF8
}

$dateText = Get-Date -Format "yyyy-MM-dd"
$entry = New-Object System.Collections.Generic.List[string]
$entry.Add("")
$entry.Add(("## {0} - {1}" -f $dateText, $SessionLabel))
$entry.Add(("- Mode: {0}" -f $Mode))
$entry.Add("- Command:")
$entry.Add(("  - {0}" -f $Command))
$entry.Add(("- Result: {0} (exit code {1})" -f $Result, $ExitCode))

if ($Artifacts -and $Artifacts.Count -gt 0) {
    $entry.Add("- Artifacts:")
    foreach ($artifact in $Artifacts) {
        if (-not [string]::IsNullOrWhiteSpace($artifact)) {
            $entry.Add(("  - {0}" -f $artifact))
        }
    }
}

if ($Notes -and $Notes.Count -gt 0) {
    $entry.Add("- Notes:")
    foreach ($note in $Notes) {
        if (-not [string]::IsNullOrWhiteSpace($note)) {
            $entry.Add(("  - {0}" -f $note))
        }
    }
}

Add-Content -Path $historyPath -Value $entry -Encoding UTF8
Write-Host "Execution history updated: $historyPath" -ForegroundColor Green
