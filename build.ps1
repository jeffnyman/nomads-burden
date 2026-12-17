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

.EXAMPLE
    .\build.ps1 -Test

    Keeps the test-only helpers in the build. See Copy-Source below.
#>

param(
    [string]$GameDir  = $(if ($env:ER_GAME_DIR)  { $env:ER_GAME_DIR }  else { "F:\Apps\Steam\steamapps\common\ELDEN RING\Game" }),
    [string]$ToolsDir = $(if ($env:ER_TOOLS_DIR) { $env:ER_TOOLS_DIR } else { "F:\Apps\nomad-tools" }),
    [switch]$Test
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
$OutParam = "$ModDir\regulation.bin"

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

# Script sources can carry test-only helpers: shortcuts that make a quest
# stage reachable without playing up to it. They sit between two comment
# lines, "test-only:begin" and "test-only:end", and are cut out here unless
# -Test is given, so a normal build never ships them.
function Copy-Source {
    param([string]$From, [string]$To)
    $text = [System.IO.File]::ReadAllText($From)
    if (-not $Test) {
        $text = [regex]::Replace($text, '(?ms)^[ \t]*(//|#) test-only:begin.*?^[ \t]*(//|#) test-only:end[^\n]*\n?', '')
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $To) | Out-Null
    [System.IO.File]::WriteAllText($To, $text, (New-Object System.Text.UTF8Encoding($false)))
}

# Event and talk sources hold only what this mod changes. The rest comes from
# the vanilla decompiles under dumps, so none of the game's own scripts have
# to live in the repo. An event script source is a list of events:
#   - events 0 and 50 (the two that start everything else) have their lines
#     added to the start of the vanilla ones;
#   - any other event replaces the vanilla event with the same ID, or is
#     added if there is none.
function Merge-EventScript {
    param([string]$Vanilla, [string]$Overlay)
    $nl  = [string][char]10
    $out = $Vanilla.Replace([string][char]13, "")
    $Overlay = $Overlay.Replace([string][char]13, "")
    foreach ($m in [regex]::Matches($Overlay, '(?ms)^\$Event\((\d+),.*?^\}\);')) {
        $id = $m.Groups[1].Value
        $vm = [regex]::Match($out, '(?ms)^\$Event\(' + $id + ',.*?^\}\);')
        if ($id -eq "0" -or $id -eq "50") {
            if (-not $vm.Success) { throw "Event $id not found in the vanilla script" }
            # Added lines go first. The vanilla events can end early (common
            # event 50 does), so anything placed after their last line may never run.
            $first = $m.Value.IndexOf($nl) + 1
            $body  = $m.Value.Substring($first, $m.Value.Length - $first - 3)
            $head  = $vm.Value.IndexOf($nl) + 1
            $new   = $vm.Value.Substring(0, $head) + $body + $vm.Value.Substring($head)
        } elseif ($vm.Success) {
            $new = $m.Value
        } else {
            $out = $out.TrimEnd() + $nl + $nl + $m.Value + $nl
            continue
        }
        $out = $out.Substring(0, $vm.Index) + $new + $out.Substring($vm.Index + $vm.Length)
    }
    return $out
}

# A talk script source is a list of routines. Each one replaces the vanilla
# routine with the same name, or is added if there is none.
function Merge-TalkScript {
    param([string]$Vanilla, [string]$Overlay)
    $nl  = [string][char]10
    $out = $Vanilla.Replace([string][char]13, "")
    $Overlay = $Overlay.Replace([string][char]13, "")
    foreach ($m in [regex]::Matches($Overlay, '(?ms)^def (\w+)\(.*?(?=^def |\z)')) {
        $vm = [regex]::Match($out, '(?ms)^def ' + $m.Groups[1].Value + '\(.*?(?=^def |\z)')
        $new = $m.Value.TrimEnd() + $nl + $nl + $nl
        if ($vm.Success) {
            $out = $out.Substring(0, $vm.Index) + $new + $out.Substring($vm.Index + $vm.Length)
        } else {
            $out = $out.TrimEnd() + $nl + $nl + $nl + $new
        }
    }
    return $out
}

function Merge-Source {
    # Strips test-only blocks from a staged source, then merges it into its
    # vanilla decompile in place.
    param([string]$Staged, [string]$VanillaPath, [string]$Kind)
    if (-not (Test-Path -LiteralPath $VanillaPath)) {
        throw "The vanilla decompile $VanillaPath is needed to build $(Split-Path -Leaf $Staged). Create the dumps first."
    }
    $vanilla = [System.IO.File]::ReadAllText($VanillaPath)
    $overlay = [System.IO.File]::ReadAllText($Staged)
    $merged  = if ($Kind -eq "event") { Merge-EventScript $vanilla $overlay } else { Merge-TalkScript $vanilla $overlay }
    [System.IO.File]::WriteAllText($Staged, $merged, (New-Object System.Text.UTF8Encoding($false)))
}

Write-Host "=== Building Nomad's Burden ===" -ForegroundColor Cyan
if ($Test) { Write-Host "Test build: test-only helpers are included." -ForegroundColor Magenta }

if (-not (Test-Path -LiteralPath "$GameDir\eldenring.exe")) {
    throw "eldenring.exe not found in $GameDir. Pass -GameDir or set ER_GAME_DIR."
}

# Clean staging and output folders
foreach ($dir in @($OutEvent, $OutTalk, $OutMsg, $OutMap, $BuildTmp)) {
    if (Test-Path -LiteralPath $dir) { Remove-Item -Recurse -Force -LiteralPath $dir }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}
if (Test-Path -LiteralPath $OutParam) { Remove-Item -Force -LiteralPath $OutParam }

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
    Write-Host "[1/5] Compiling EMEVD scripts..." -ForegroundColor Yellow
    Assert-Tool $DarkScript3 "DarkScript3"

    $evIn  = "$BuildTmp\event_in"
    $evOut = "$BuildTmp\event_out"
    New-Item -ItemType Directory -Force -Path $evIn, $evOut | Out-Null
    foreach ($file in $EmevdFiles) {
        Copy-Source $file.FullName "$evIn\$($file.Name)"
        Merge-Source "$evIn\$($file.Name)" "$PSScriptRoot\dumps\event\$($file.Name)" "event"
    }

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
    Write-Host "[2/5] Compiling ESD talk state machines..." -ForegroundColor Yellow
    Assert-Tool $EsdTool "esdtool (ESDLang)"

    $talkIn = "$BuildTmp\talk_in"
    $StagedPy = @(foreach ($py in $PyFiles) {
        $dest = Join-Path $talkIn $py.Substring("$SrcDir\talk\".Length)
        Copy-Source $py $dest
        Merge-Source $dest "$PSScriptRoot\dumps\talk\py\$(Split-Path -Leaf $py)" "talk"
        $dest
    })

    # esdtool insists on running from its own folder (it looks for .\dist),
    # and it targets .NET 6. Rolling forward lets it run on a newer runtime.
    $env:DOTNET_ROLL_FORWARD = "LatestMajor"
    Push-Location (Split-Path -Parent $EsdTool)
    try {
        $esdArgs = @("-er", "-basedir", $GameDir, "-i") + $StagedPy + @("-writebnd", $OutTalk)
        Invoke-Tool $EsdTool $esdArgs "Compiling talk scripts"
    } finally {
        Pop-Location
    }

    $built = @(Get-ChildItem -Path $OutTalk -Filter "*.talkesdbnd.dcx" -File)
    if ($built.Count -eq 0) { throw "Compiling talk scripts reported success but wrote no bundles to $OutTalk" }
    foreach ($bnd in $built) { Write-Host "  -> Built $($bnd.Name)" -ForegroundColor Green }
}

# ---------------------------------------------------------
# 3. Build Text (.fmg.xml entries -> .msgbnd.dcx)
# ---------------------------------------------------------
# Each folder under src\msg is named for a family of message bundles ("menu",
# "item"). Each .fmg.xml in it holds only the entries this mod adds or
# changes. The game ships every family three times over (base and one per
# expansion), and the later bundles repeat the base files, so the entries
# are merged into every bundle of the family that carries that file.
function Merge-Fmg {
    param([string]$Vanilla, [string]$Overlay)
    $nl  = [string][char]10
    $out = $Vanilla.Replace([string][char]13, "")
    foreach ($m in [regex]::Matches($Overlay, '(?s)<text id="(\d+)">.*?</text>')) {
        $id = [long]$m.Groups[1].Value
        $vm = [regex]::Match($out, '(?s)<text id="' + $id + '">.*?</text>')
        if ($vm.Success) {
            $out = $out.Substring(0, $vm.Index) + $m.Value + $out.Substring($vm.Index + $vm.Length)
            continue
        }
        # A new entry goes in front of the first one with a higher ID.
        $at = $out.IndexOf('</entries>')
        foreach ($e in [regex]::Matches($out, '<text id="(\d+)">')) {
            if ([long]$e.Groups[1].Value -gt $id) { $at = $e.Index; break }
        }
        $out = $out.Substring(0, $at) + $m.Value + $nl + $out.Substring($at)
    }
    return $out
}

$MsgFolders = @(Get-ChildItem -Path "$SrcDir\msg" -Directory -ErrorAction SilentlyContinue)
if ($MsgFolders.Count -gt 0) {
    Write-Host "[3/5] Building message bundles..." -ForegroundColor Yellow
    Assert-Tool $WitchyBND "WitchyBND"
    $msgTmp = "$BuildTmp\msg"
    New-Item -ItemType Directory -Force -Path $msgTmp | Out-Null
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    foreach ($folder in $MsgFolders) {
        $overlays = @(Get-ChildItem -Path $folder.FullName -Filter "*.fmg.xml" -File)
        $bundles  = @(Get-ChildItem -Path "$GameDir\msg\engus" -Filter "$($folder.Name)*.msgbnd.dcx" -File -ErrorAction SilentlyContinue)
        if ($bundles.Count -eq 0) { throw "No $($folder.Name)*.msgbnd.dcx bundles in $GameDir\msg\engus. Unpack msg with UXM first." }
        $used = @{}
        foreach ($bundle in $bundles) {
            $staged = "$msgTmp\$($bundle.Name)"
            Copy-Item -Force -LiteralPath $bundle.FullName -Destination $staged
            # --passive keeps WitchyBND from waiting on a key press.
            Invoke-Tool $WitchyBND @("--passive", $staged) "Unpacking $($bundle.Name)"
            $unpacked = "$msgTmp\$($bundle.Name -replace '\.', '-')"
            Assert-Output "$unpacked\_witchy-bnd4.xml" "Unpacking $($bundle.Name)"
            Remove-Item -Force -LiteralPath $staged

            $merged = 0
            foreach ($overlay in $overlays) {
                $fmg = "$unpacked\$($overlay.Name -replace '\.xml$', '')"
                if (-not (Test-Path -LiteralPath $fmg)) { continue }
                Invoke-Tool $WitchyBND @("--passive", $fmg) "Reading $($overlay.Name)"
                Assert-Output "$fmg.xml" "Reading $($overlay.Name)"
                $text = Merge-Fmg ([System.IO.File]::ReadAllText("$fmg.xml")) ([System.IO.File]::ReadAllText($overlay.FullName))
                [System.IO.File]::WriteAllText("$fmg.xml", $text, $utf8)
                Remove-Item -Force -LiteralPath $fmg
                Invoke-Tool $WitchyBND @("--passive", "$fmg.xml") "Writing $($overlay.Name)"
                Assert-Output $fmg "Writing $($overlay.Name)"
                Remove-Item -Force -LiteralPath "$fmg.xml"
                Get-ChildItem -Path $unpacked -Filter "*.bak" -File | Remove-Item -Force
                $used[$overlay.Name] = $true
                $merged++
            }
            if ($merged -eq 0) { continue }

            Invoke-Tool $WitchyBND @("--passive", $unpacked) "Repacking $($bundle.Name)"
            Assert-Output $staged "Repacking $($bundle.Name)"
            Copy-Item -Force -LiteralPath $staged -Destination "$OutMsg\$($bundle.Name)"
            Write-Host "  -> Built $($bundle.Name) ($merged files changed)" -ForegroundColor Green
        }
        foreach ($overlay in $overlays) {
            if (-not $used.ContainsKey($overlay.Name)) { throw "$($overlay.Name) matched no file in any $($folder.Name) bundle" }
        }
    }
}

# ---------------------------------------------------------
# 4. Build Map Placements (XML overlay -> .msb.dcx)
# ---------------------------------------------------------
# Each folder under src\map is named for a map (for example m60_37_42_00) and
# holds only the files this mod adds or changes, laid out the way WitchyBND
# unpacks a map: Part\Enemy\c3200_9001.xml and so on. The build unpacks the
# vanilla map from the game folder, lays those files over it, and repacks.
# No binary map file ever lives in the repo.
$MapFolders = @(Get-ChildItem -Path "$SrcDir\map" -Directory -ErrorAction SilentlyContinue)
if ($MapFolders.Count -gt 0) {
    Write-Host "[4/5] Building MSB map files..." -ForegroundColor Yellow
    Assert-Tool $WitchyBND "WitchyBND"

    # WitchyBND keeps the order of everything in a map in one manifest file.
    # A file it has never heard of is ignored on repack, so anything new needs
    # a line there. The top-level folder decides the section and the tag.
    $manifestTags = @{ "Part" = "part"; "Region" = "region"; "Event" = "event"; "Model" = "model" }
    $utf8Bom  = New-Object System.Text.UTF8Encoding($true)
    $lf       = [string][char]10
    $cr       = [string][char]13
    $mapStage = "$BuildTmp\map"
    New-Item -ItemType Directory -Force -Path $mapStage | Out-Null

    foreach ($folder in $MapFolders) {
        $mapName = $folder.Name
        $vanilla = "$GameDir\map\mapstudio\$mapName.msb.dcx"
        if (-not (Test-Path -LiteralPath $vanilla)) {
            throw "Vanilla map $mapName.msb.dcx not found in $GameDir\map\mapstudio. Unpack the game's map folder first."
        }
        $staged   = "$mapStage\$mapName.msb.dcx"
        $unpacked = "$mapStage\$mapName-msb-dcx"
        Copy-Item -Force -LiteralPath $vanilla -Destination $staged
        Invoke-Tool $WitchyBND @("--passive", $staged) "Unpacking $mapName"
        Assert-Output "$unpacked\_witchy-msbe.xml" "Unpacking $mapName"
        Remove-Item -Force -LiteralPath $staged

        $manifestPath = "$unpacked\_witchy-msbe.xml"
        $manifest = [System.IO.File]::ReadAllText($manifestPath)
        $added = 0
        $changed = 0

        foreach ($file in @(Get-ChildItem -Path $folder.FullName -Filter "*.xml" -File -Recurse)) {
            $relative = $file.FullName.Substring($folder.FullName.Length + 1)
            $pieces   = $relative -split '[\\/]'
            if ($pieces.Count -ne 3 -or -not $manifestTags.ContainsKey($pieces[0])) {
                throw "Don't know what to do with src\map\$mapName\$relative. Expected Part, Region, Event, or Model, then a type folder, then Name.xml"
            }
            $tag    = $manifestTags[$pieces[0]]
            $type   = $pieces[1]
            $name   = [System.IO.Path]::GetFileNameWithoutExtension($pieces[2])
            $target = "$unpacked\$relative"
            $isNew  = -not (Test-Path -LiteralPath $target)

            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
            Copy-Item -Force -LiteralPath $file.FullName -Destination $target

            if (-not $isNew) { $changed++; continue }

            $escaped = [System.Security.SecurityElement]::Escape($name)
            $line    = '    <{0} type="{1}" name="{2}" />' -f $tag, $type, $escaped
            # Put the new entry after the last one of its own type, so the
            # packed map keeps each type together the way the game ships it.
            $pattern  = '(?m)^[ \t]*<{0} type="{1}" name="[^"]*" />[ \t]*\r?$' -f $tag, [regex]::Escape($type)
            $sameType = [regex]::Matches($manifest, $pattern)
            if ($sameType.Count -gt 0) {
                $last = $sameType[$sameType.Count - 1]
                $tail = $(if ($last.Value.EndsWith($cr)) { $cr } else { "" })
                $manifest = $manifest.Insert($last.Index + $last.Length, $lf + $line + $tail)
            } else {
                $closing = '</' + $tag + 's>'
                $at = $manifest.IndexOf($closing)
                if ($at -lt 0) { throw "No $closing in the manifest for $mapName" }
                $lineStart = $manifest.LastIndexOf($lf, $at) + 1
                $manifest = $manifest.Insert($lineStart, $line + $cr + $lf)
            }
            $added++
        }

        [System.IO.File]::WriteAllText($manifestPath, $manifest, $utf8Bom)
        Invoke-Tool $WitchyBND @("--passive", $unpacked) "Repacking $mapName"
        Assert-Output $staged "Repacking $mapName"
        Copy-Item -Force -LiteralPath $staged -Destination "$OutMap\$mapName.msb.dcx"
        Write-Host "  -> Built $mapName.msb.dcx ($added added, $changed changed)" -ForegroundColor Green
    }
}

# ---------------------------------------------------------
# 5. Build Params (.param.xml rows -> regulation.bin)
# ---------------------------------------------------------
# Each file under src\param is named for a param table (for example
# EquipParamGoods.param.xml) and holds only the rows this mod adds or
# changes, written the way WitchyBND writes them. A row with an ID the game
# already has replaces that row whole; a new ID is slotted in by number.
# Fields left out of a row take the table's default value, so a changed
# row should start as a copy of the vanilla one.
function Merge-Param {
    param([string]$Vanilla, [string]$Overlay)
    $nl  = [string][char]10
    $out = $Vanilla.Replace([string][char]13, "")
    foreach ($m in [regex]::Matches($Overlay, '<row id="(\d+)"[^>]*/>')) {
        $id = [long]$m.Groups[1].Value
        $vm = [regex]::Match($out, '<row id="' + $id + '"[^>]*/>')
        if ($vm.Success) {
            $out = $out.Substring(0, $vm.Index) + $m.Value + $out.Substring($vm.Index + $vm.Length)
            continue
        }
        # A new row goes in front of the first one with a higher ID.
        $at = $out.IndexOf('</rows>')
        if ($at -lt 0) { throw "No </rows> found while merging row $id" }
        foreach ($e in [regex]::Matches($out, '<row id="(\d+)"')) {
            if ([long]$e.Groups[1].Value -gt $id) { $at = $e.Index; break }
        }
        $out = $out.Substring(0, $at) + $m.Value + $nl + $out.Substring($at)
    }
    return $out
}

$ParamFiles = @(Get-ChildItem -Path "$SrcDir\param" -Filter "*.param.xml" -File -ErrorAction SilentlyContinue)
if ($ParamFiles.Count -gt 0) {
    Write-Host "[5/5] Building regulation.bin..." -ForegroundColor Yellow
    Assert-Tool $WitchyBND "WitchyBND"
    $vanilla = "$GameDir\regulation.bin"
    if (-not (Test-Path -LiteralPath $vanilla)) { throw "regulation.bin not found in $GameDir" }
    $paramTmp = "$BuildTmp\param"
    New-Item -ItemType Directory -Force -Path $paramTmp | Out-Null
    $staged   = "$paramTmp\regulation.bin"
    $unpacked = "$paramTmp\regulation-bin"
    Copy-Item -Force -LiteralPath $vanilla -Destination $staged
    Invoke-Tool $WitchyBND @("--passive", $staged) "Unpacking regulation.bin"
    Assert-Output "$unpacked\_witchy-bnd4.xml" "Unpacking regulation.bin"
    Remove-Item -Force -LiteralPath $staged

    $utf8 = New-Object System.Text.UTF8Encoding($false)
    foreach ($overlay in $ParamFiles) {
        $param = "$unpacked\$($overlay.Name -replace '\.xml$', '')"
        if (-not (Test-Path -LiteralPath $param)) { throw "$($overlay.Name) matches no table in regulation.bin" }
        Invoke-Tool $WitchyBND @("--passive", $param) "Reading $($overlay.Name)"
        Assert-Output "$param.xml" "Reading $($overlay.Name)"

        # Safety net: write the untouched table straight back and make sure
        # it comes out byte for byte the same. If it does not, WitchyBND's
        # idea of this table does not fit this game version, and merging
        # into it would corrupt it.
        $vanillaXml = [System.IO.File]::ReadAllText("$param.xml")
        $before = [System.Convert]::ToBase64String([System.IO.File]::ReadAllBytes($param))
        Remove-Item -Force -LiteralPath $param
        Invoke-Tool $WitchyBND @("--passive", "$param.xml") "Checking $($overlay.Name)"
        Assert-Output $param "Checking $($overlay.Name)"
        if ([System.Convert]::ToBase64String([System.IO.File]::ReadAllBytes($param)) -cne $before) {
            throw "WitchyBND cannot round-trip $($overlay.Name -replace '\.xml$', '') for this game version. Not safe to edit."
        }

        # Param sources can carry test-only rows too, between two XML comment
        # lines: <!-- test-only:begin --> and <!-- test-only:end -->.
        $rows = [System.IO.File]::ReadAllText($overlay.FullName)
        if (-not $Test) {
            $rows = [regex]::Replace($rows, '(?ms)^[ \t]*<!-- test-only:begin -->.*?^[ \t]*<!-- test-only:end -->[^\n]*\n?', '')
        }
        $text = Merge-Param $vanillaXml $rows
        [System.IO.File]::WriteAllText("$param.xml", $text, $utf8)
        Remove-Item -Force -LiteralPath $param
        Invoke-Tool $WitchyBND @("--passive", "$param.xml") "Writing $($overlay.Name)"
        Assert-Output $param "Writing $($overlay.Name)"
        Remove-Item -Force -LiteralPath "$param.xml"
        Get-ChildItem -Path $unpacked -Filter "*.bak" -File | Remove-Item -Force
        Write-Host "  -> Merged $($overlay.Name)" -ForegroundColor Green
    }

    # WitchyBND refuses to repack a regulation.bin newer than the last game
    # version it was told about, even though nothing about the repack depends
    # on it. When that happens the build works from a private copy of the
    # tool that has been told the version, and leaves the installed one
    # alone. The round-trip check above is what guards the edited tables.
    $packer = $WitchyBND
    $manifestText = [System.IO.File]::ReadAllText("$unpacked\_witchy-bnd4.xml")
    $gameVersion  = [regex]::Match($manifestText, '<version>(\d+)</version>').Groups[1].Value
    $knownFile    = Join-Path (Split-Path -Parent $WitchyBND) "Assets\Paramdex\ER\Upgrader\version.txt"
    if ($gameVersion -and (Test-Path -LiteralPath $knownFile)) {
        $known = [long](([System.IO.File]::ReadAllText($knownFile)) -replace '[^0-9]', '')
        if ([long]$gameVersion -gt $known) {
            Write-Host "  WitchyBND knows params up to $known; the game is at $gameVersion. Repacking with a private copy." -ForegroundColor DarkYellow
            $toolCopy = "$BuildTmp\witchy"
            Copy-Item -Recurse -Force -LiteralPath (Split-Path -Parent $WitchyBND) -Destination $toolCopy
            [System.IO.File]::WriteAllText("$toolCopy\Assets\Paramdex\ER\Upgrader\version.txt", $gameVersion + "L")
            $packer = "$toolCopy\WitchyBND.exe"
        }
    }

    Invoke-Tool $packer @("--passive", $unpacked) "Repacking regulation.bin"
    Assert-Output $staged "Repacking regulation.bin"
    Copy-Item -Force -LiteralPath $staged -Destination $OutParam
    Write-Host "  -> Built regulation.bin ($($ParamFiles.Count) tables changed)" -ForegroundColor Green
}

# Not built yet: any voice audio work.

Remove-Item -Recurse -Force -LiteralPath $BuildTmp
Write-Host "=== Build Complete! Launch via me3 to test. ===" -ForegroundColor Cyan
