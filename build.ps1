<#
.SYNOPSIS
    Compiles human-readable Elden Ring quest scripts from ./src/ into ./mod/
    for testing with Mod Engine.

.DESCRIPTION
    Paths default to my own machine layout. Override them with parameters or
    with the ER_GAME_DIR and ER_TOOLS_DIR environment variables.

    Every step verifies that the file it was supposed to produce actually
    exists. A step that produces nothing is a build failure, not a quiet skip.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\build.ps1

.EXAMPLE
    .\build.ps1 -GameDir "D:\Games\ELDEN RING\Game" -ToolsDir "D:\ModTools"
#>

param(
    [string]$GameDir  = $(if ($env:ER_GAME_DIR)  { $env:ER_GAME_DIR }  else { "F:\Apps\Steam\steamapps\common\ELDEN RING\Game" }),
    [string]$ToolsDir = $(if ($env:ER_TOOLS_DIR) { $env:ER_TOOLS_DIR } else { "F:\Apps\nomad-tools" })
)

$ErrorActionPreference = "Stop"

# --- Configuration Paths ---
$SrcDir   = "$PSScriptRoot\src"
$ModDir   = "$PSScriptRoot\mod"
$BuildTmp = "$PSScriptRoot\.build_tmp"

# Tool folders keep their release names (for example WitchyBND-v3.0.0.1-win-x64),
# so each one is matched by prefix. If several versions sit side by side, the
# last one by name wins.
function Resolve-Tool {
    param([string]$FolderPrefix, [string]$ExeName)
    $hit = Get-ChildItem -Path $ToolsDir -Directory -Filter "$FolderPrefix*" -ErrorAction SilentlyContinue |
        Sort-Object Name |
        ForEach-Object { Join-Path $_.FullName $ExeName } |
        Where-Object { Test-Path -LiteralPath $_ } |
        Select-Object -Last 1
    if ($hit) { return $hit }
    return (Join-Path $ToolsDir "$FolderPrefix\$ExeName")
}

$DarkScript3 = Resolve-Tool "DarkScript3" "DarkScript3.exe"
$EsdTool     = Resolve-Tool "esdtool"     "esdtool.exe"
$WitchyBND   = Resolve-Tool "WitchyBND"   "WitchyBND.exe"

# Output folders this script owns. These get wiped on every build so stale
# files from an earlier build can never leak into a test run.
$OutEvent = "$ModDir\event"
$OutTalk  = "$ModDir\script\talk"
$OutMsg   = "$ModDir\msg\engus"
$OutMap   = "$ModDir\map\mapstudio"

function Assert-Tool {
    param([string]$Path, [string]$Name)
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "$Name not found (looked for $Path). Install it under $ToolsDir, or pass -ToolsDir."
    }
}

function Invoke-Tool {
    # Some of these tools are GUI-subsystem executables. PowerShell does not
    # wait for those when they are called bare, which leaves $LASTEXITCODE
    # stale. Piping the output forces a wait and a real exit code.
    param([string]$Exe, [string[]]$Arguments, [string]$What)
    $global:LASTEXITCODE = 0
    & $Exe @Arguments | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "$What failed (exit code $LASTEXITCODE)" }
}

function Assert-Output {
    param([string]$Path, [string]$What)
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "$What reported success but did not produce $Path"
    }
}

Write-Host "=== Building Nomad's Burden ===" -ForegroundColor Cyan

if (-not (Test-Path -LiteralPath "$GameDir\eldenring.exe")) {
    throw "eldenring.exe not found in $GameDir. Pass -GameDir or set ER_GAME_DIR."
}

# Clean staging and output folders
foreach ($dir in @($OutEvent, $OutTalk, $OutMsg, $OutMap, $BuildTmp)) {
    if (Test-Path -LiteralPath $dir) { Remove-Item -Recurse -Force -LiteralPath $dir }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

# ---------------------------------------------------------
# 1. Compile EMEVD Event Scripts (.emevd.dcx.js -> .emevd.dcx)
# ---------------------------------------------------------
# DarkScript3 names its decompiled files <map>.emevd.dcx.js and compiles a
# whole folder at a time. Every map script links to common_func, so that file
# has to sit in the input folder even when it isn't being changed. If src
# doesn't carry its own copy, the vanilla one from dumps is staged, and only
# the files that came from src are copied into the mod.
$EmevdFiles = @(Get-ChildItem -Path "$SrcDir\event" -Filter "*.emevd.dcx.js" -File -ErrorAction SilentlyContinue)
if ($EmevdFiles.Count -gt 0) {
    Write-Host "[1/4] Compiling EMEVD scripts..." -ForegroundColor Yellow
    Assert-Tool $DarkScript3 "DarkScript3"

    $evIn  = "$BuildTmp\event_in"
    $evOut = "$BuildTmp\event_out"
    New-Item -ItemType Directory -Force -Path $evIn, $evOut | Out-Null
    $EmevdFiles | Copy-Item -Destination $evIn

    $linked = "common_func.emevd.dcx.js"
    if (-not (Test-Path -LiteralPath "$evIn\$linked")) {
        $vanillaLinked = "$PSScriptRoot\dumps\event\$linked"
        if (-not (Test-Path -LiteralPath $vanillaLinked)) {
            throw "$linked is needed to compile event scripts. Decompile the vanilla event folder into dumps\event first."
        }
        Copy-Item -LiteralPath $vanillaLinked -Destination $evIn
    }

    # DarkScript3 targets .NET 6. Rolling forward lets it run on a newer runtime.
    # The /cmd switch must reach it untouched: Git Bash rewrites it into a path,
    # which opens the editor window instead.
    $env:DOTNET_ROLL_FORWARD = "Major"
    Push-Location (Split-Path -Parent $DarkScript3)
    try {
        Invoke-Tool $DarkScript3 @("/cmd", "-compile", "-game", "er", "-indir", $evIn, "-outdir", $evOut) "Compiling event scripts"
    } finally {
        Pop-Location
    }

    foreach ($file in $EmevdFiles) {
        $outName  = $file.Name -replace '\.js$', ''
        Assert-Output "$evOut\$outName" "Compiling $($file.Name)"
        Copy-Item -Force -LiteralPath "$evOut\$outName" -Destination "$OutEvent\$outName"
        Write-Host "  -> Built $outName" -ForegroundColor Green
    }
}

# ---------------------------------------------------------
# 2. Compile ESD Talk Scripts (.py -> <map>.talkesdbnd.dcx)
# ---------------------------------------------------------
# esdtool works out which per-map bundle each script belongs to from the
# vanilla game files. It starts from the vanilla bundle, swaps in the scripts
# compiled here, and writes the result to the output folder.
$PyFiles = @(Get-ChildItem -Path "$SrcDir\talk" -Filter "*.py" -File -Recurse -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
if ($PyFiles.Count -gt 0) {
    Write-Host "[2/4] Compiling ESD talk state machines..." -ForegroundColor Yellow
    Assert-Tool $EsdTool "esdtool (ESDLang)"

    # esdtool insists on running from its own folder (it looks for .\dist),
    # and it targets .NET 6. Rolling forward lets it run on a newer runtime.
    $env:DOTNET_ROLL_FORWARD = "LatestMajor"
    Push-Location (Split-Path -Parent $EsdTool)
    try {
        $esdArgs = @("-er", "-basedir", $GameDir, "-i") + $PyFiles + @("-writebnd", $OutTalk)
        Invoke-Tool $EsdTool $esdArgs "Compiling talk scripts"
    } finally {
        Pop-Location
    }

    $built = @(Get-ChildItem -Path $OutTalk -Filter "*.talkesdbnd.dcx" -File)
    if ($built.Count -eq 0) { throw "Compiling talk scripts reported success but wrote no bundles to $OutTalk" }
    foreach ($bnd in $built) { Write-Host "  -> Built $($bnd.Name)" -ForegroundColor Green }
}

# ---------------------------------------------------------
# 3. Repack Text / Subtitles (.fmg.xml -> .fmg -> .msgbnd.dcx)
# ---------------------------------------------------------
# Each folder under src\msg is one unpacked message bundle, exactly as
# WitchyBND left it. Repacking is two passes: every .fmg.xml back to .fmg,
# then the folder back to a bundle.
$MsgFolders = @(Get-ChildItem -Path "$SrcDir\msg" -Directory -ErrorAction SilentlyContinue)
if ($MsgFolders.Count -gt 0) {
    Write-Host "[3/4] Repacking FMG message binders..." -ForegroundColor Yellow
    Assert-Tool $WitchyBND "WitchyBND"
    foreach ($folder in $MsgFolders) {
        $stageFolder = "$BuildTmp\$($folder.Name)"
        Copy-Item -Recurse -Force -LiteralPath $folder.FullName -Destination $stageFolder

        # --passive keeps WitchyBND from waiting on a key press. Without it,
        # a run with no console attached crashes at the final prompt.
        # TODO: confirm how the repack treats the leftover .fmg.xml files.
        foreach ($fmgXml in @(Get-ChildItem -Path $stageFolder -Filter "*.fmg.xml" -File -Recurse)) {
            Invoke-Tool $WitchyBND @("--passive", $fmgXml.FullName) "Serializing $($fmgXml.Name)"
        }

        $before = @(Get-ChildItem -Path $BuildTmp -File | ForEach-Object { $_.FullName })
        Invoke-Tool $WitchyBND @("--passive", $stageFolder) "Repacking $($folder.Name)"
        $packed = @(Get-ChildItem -Path $BuildTmp -File | Where-Object { $before -notcontains $_.FullName })

        # Find the bundle by what appeared, not by guessing its name. The
        # unpacked folder name does not match the packed file name.
        if ($packed.Count -ne 1) {
            throw "Repacking $($folder.Name) produced $($packed.Count) files in $BuildTmp, expected exactly 1"
        }
        Copy-Item -Force -LiteralPath $packed[0].FullName -Destination "$OutMsg\$($packed[0].Name)"
        Write-Host "  -> Built $($packed[0].Name)" -ForegroundColor Green
    }
}

# ---------------------------------------------------------
# 4. Copy Map Placements (.msb.dcx edited via Smithbox)
# ---------------------------------------------------------
$MsbFiles = @(Get-ChildItem -Path "$SrcDir\map" -Filter "*.msb.dcx" -File -ErrorAction SilentlyContinue)
if ($MsbFiles.Count -gt 0) {
    Write-Host "[4/4] Copying MSB map files..." -ForegroundColor Yellow
    foreach ($msb in $MsbFiles) {
        Copy-Item -Force -LiteralPath $msb.FullName -Destination "$OutMap\$($msb.Name)"
        Write-Host "  -> Copied $($msb.Name)" -ForegroundColor Green
    }
}

# Not built yet: TalkParam rows (regulation.bin) and any voice audio work.
# Both need a decision on source format before they get a step here.

Remove-Item -Recurse -Force -LiteralPath $BuildTmp
Write-Host "=== Build Complete! Launch via Mod Engine to test. ===" -ForegroundColor Cyan
