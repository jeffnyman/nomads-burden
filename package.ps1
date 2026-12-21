<#
.SYNOPSIS
    Builds the mod and packs it into a zip that somebody can unzip and play.

.DESCRIPTION
    Runs build.ps1 as a normal build (never a test build), then gathers the
    result with a me3 profile and a readme into
    dist\NomadsBurden-<version>.zip.

    The version comes from the first entry in CHANGELOG.md unless you pass
    one. The zip holds modified copies of the game's own files, which is why
    dist\ is ignored by Git and never goes in the repo.

    There is deliberately no launcher script in the zip. A batch file that
    starts another program is exactly what virus scanners on download sites
    flag, so the readme gives the one command to paste instead.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\package.ps1

.EXAMPLE
    .\package.ps1 -Version 0.2.0 -GameDir "D:\Games\ELDEN RING\Game" -ToolsDir "D:\ModTools"
#>

param(
    [string]$Version,
    [string]$GameDir  = $(if ($env:ER_GAME_DIR)  { $env:ER_GAME_DIR }  else { "F:\Apps\Steam\steamapps\common\ELDEN RING\Game" }),
    [string]$ToolsDir = $(if ($env:ER_TOOLS_DIR) { $env:ER_TOOLS_DIR } else { "F:\Apps\nomad-tools" })
)

$ErrorActionPreference = "Stop"

$ModDir     = "$PSScriptRoot\mod"
$PackageSrc = "$PSScriptRoot\package"
$DistDir    = "$PSScriptRoot\dist"

if (-not $Version) {
    $heading = Select-String -Path "$PSScriptRoot\CHANGELOG.md" -Pattern '^## (\d+\.\d+\.\d+)' | Select-Object -First 1
    if (-not $heading) { throw "No version heading found in CHANGELOG.md. Pass -Version." }
    $Version = $heading.Matches[0].Groups[1].Value
}

$gameExe = "$GameDir\eldenring.exe"
if (-not (Test-Path -LiteralPath $gameExe)) { throw "eldenring.exe not found in $GameDir. Pass -GameDir." }
$gameVersion = (Get-Item -LiteralPath $gameExe).VersionInfo.ProductVersion

Write-Host "=== Packaging Nomad's Burden $Version (game $gameVersion) ===" -ForegroundColor Cyan

# A normal build, always. Test helpers have no business in a download.
& "$PSScriptRoot\build.ps1" -GameDir $GameDir -ToolsDir $ToolsDir
if (-not (Test-Path -LiteralPath "$ModDir\regulation.bin")) { throw "The build left no regulation.bin in $ModDir." }

$name  = "NomadsBurden-$Version"
$stage = "$DistDir\$name"
$zip   = "$DistDir\$name.zip"
if (Test-Path -LiteralPath $stage) { Remove-Item -Recurse -Force -LiteralPath $stage }
if (Test-Path -LiteralPath $zip)   { Remove-Item -Force -LiteralPath $zip }
New-Item -ItemType Directory -Force -Path $stage | Out-Null

Copy-Item -Recurse -LiteralPath $ModDir -Destination "$stage\mod"
Copy-Item -LiteralPath "$PackageSrc\nomads-burden.me3"      -Destination $stage
Copy-Item -LiteralPath "$PSScriptRoot\LICENSE"               -Destination "$stage\LICENSE.txt"
Copy-Item -LiteralPath "$PSScriptRoot\CHANGELOG.md"          -Destination "$stage\CHANGELOG.txt"

$readme = [System.IO.File]::ReadAllText("$PackageSrc\README.txt")
$readme = $readme.Replace("{{VERSION}}", $Version).Replace("{{GAME_VERSION}}", $gameVersion)
[System.IO.File]::WriteAllText("$stage\README.txt", $readme)

Compress-Archive -Path $stage -DestinationPath $zip
if (-not (Test-Path -LiteralPath $zip)) { throw "No zip was produced at $zip." }

$count = @(Get-ChildItem -Recurse -File -LiteralPath $stage).Count
$size  = [math]::Round((Get-Item -LiteralPath $zip).Length / 1MB, 1)
Write-Host "=== Packaged $count files into $zip ($size MB) ===" -ForegroundColor Cyan
