# Syncs latest no-VM artifact paths into tracking documents.
# Updates README "Completed Today", runtime pending checklist evidence lines,
# and status board latest run snapshot.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$SessionPath,

    [Parameter(Mandatory = $true)]
    [string]$PackagePath
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

function Get-RelativePathCompat {
    param(
        [Parameter(Mandatory = $true)]
        [string]$BasePath,

        [Parameter(Mandatory = $true)]
        [string]$TargetPath
    )

    $baseResolvedRoot = (Resolve-Path -Path $BasePath).Path.TrimEnd('\\')
    $baseResolved = $baseResolvedRoot + '\\'
    $targetResolved = (Resolve-Path -Path $TargetPath).Path

    if ($targetResolved.StartsWith($baseResolvedRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $targetResolved.Substring($baseResolvedRoot.Length).TrimStart('\\').Replace('\\', '/')
    }

    $baseUri = New-Object System.Uri($baseResolved)
    $targetUri = New-Object System.Uri($targetResolved)
    $relativeUri = $baseUri.MakeRelativeUri($targetUri)

    return [System.Uri]::UnescapeDataString($relativeUri.ToString()).Replace('\\', '/')
}

$sessionLeaf = Split-Path -Path $SessionPath -Leaf
$packageLeaf = Split-Path -Path $PackagePath -Leaf

$sessionRelative = "evidence/reports/$sessionLeaf"
$packageRelative = "evidence/packages/$packageLeaf"

if (-not $sessionLeaf.StartsWith("no-vm-")) {
    $sessionRelative = Get-RelativePathCompat -BasePath $projectRoot -TargetPath $SessionPath
}
if (-not $packageLeaf.StartsWith("atlas-evidence-")) {
    $packageRelative = Get-RelativePathCompat -BasePath $projectRoot -TargetPath $PackagePath
}

$sessionRelative = ($sessionRelative -replace '\\', '/').TrimStart('.')
$packageRelative = ($packageRelative -replace '\\', '/').TrimStart('.')

while ($sessionRelative.StartsWith('/')) { $sessionRelative = $sessionRelative.Substring(1) }
while ($packageRelative.StartsWith('/')) { $packageRelative = $packageRelative.Substring(1) }

$readmePath = Join-Path $projectRoot "README.md"
$runtimeChecklistPath = Join-Path $projectRoot "docs\12-runtime-pending-checklist.md"
$statusBoardPath = Join-Path $projectRoot "docs\13-project-status-board.md"

function Update-FileText {
    param(
        [string]$Path,
        [scriptblock]$Transform
    )

    $content = Get-Content -Path $Path -Raw -Encoding UTF8
    $updated = & $Transform $content

    if ($updated -ne $content) {
        Set-Content -Path $Path -Value $updated -Encoding UTF8
        Write-Host "Updated: $Path" -ForegroundColor Green
    }
    else {
        Write-Host "No change: $Path" -ForegroundColor Yellow
    }
}

function Set-LineByPrefix {
    param(
        [string]$Text,
        [string]$Prefix,
        [string]$ReplacementLine
    )

    $lines = $Text -split "`r?`n", -1
    for ($i = 0; $i -lt $lines.Length; $i++) {
        if ($lines[$i].StartsWith($Prefix)) {
            $lines[$i] = $ReplacementLine
        }
    }

    return ($lines -join "`r`n")
}

function Set-LineByContains {
    param(
        [string]$Text,
        [string]$Needle,
        [string]$ReplacementLine
    )

    $lines = $Text -split "`r?`n", -1
    for ($i = 0; $i -lt $lines.Length; $i++) {
        if ($lines[$i].Contains($Needle)) {
            $lines[$i] = $ReplacementLine
        }
    }

    return ($lines -join "`r`n")
}

Update-FileText -Path $readmePath -Transform {
    param($text)

    $text = Set-LineByContains -Text $text -Needle 'no-vm-' -ReplacementLine ('    - `{0}/`' -f $sessionRelative)
    $text = Set-LineByContains -Text $text -Needle 'atlas-evidence-' -ReplacementLine ('    - `{0}`' -f $packageRelative)

    return $text
}

Update-FileText -Path $runtimeChecklistPath -Transform {
    param($text)

    $text = Set-LineByPrefix -Text $text -Prefix '- [x] Server/no-VM evidence folder generated (' -ReplacementLine ('- [x] Server/no-VM evidence folder generated (`{0}`)' -f $sessionRelative)
    $text = Set-LineByPrefix -Text $text -Prefix '- [x] Final package zip generated (' -ReplacementLine ('- [x] Final package zip generated (`{0}`)' -f $packageRelative)

    return $text
}

Update-FileText -Path $statusBoardPath -Transform {
    param($text)

    $text = Set-LineByPrefix -Text $text -Prefix '- No-VM evidence session:' -ReplacementLine ("- No-VM evidence session: {0}/" -f $sessionRelative)
    $text = Set-LineByPrefix -Text $text -Prefix '- Latest evidence package:' -ReplacementLine ("- Latest evidence package: {0}" -f $packageRelative)

    return $text
}

Write-Host "Latest no-VM run references synced." -ForegroundColor Cyan
