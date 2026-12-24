# Nomad's Burden

An open-source restoration of Merchant Kalé's cut questline in Elden Ring.

In the shipped game, Kalé sits at the Church of Elleh from the first minutes to the last. He was meant to do a lot more than that. His voice lines, subtitles, conversation logic, and even some of his world events are still in the game files: he leaves Elleh in search of the Great Caravan, sets up shop in Liurnia, follows a cryptogram to the capital, and ends up under it, in front of the Three Fingers. This mod reconnects all of that.

An earlier restoration existed and was never open sourced. It has since been hidden, and nothing from it was available to build on. That's the reason this one is open: if I stop, somebody else can carry it.

## Where It Stands

Working in the game today:

- At the Church of Elleh, Kalé's two unused conversations about the Great Caravan and about moving on.
- His move to the Scenic Isle in Liurnia, with his mule.
- His Liurnia conversation: the burial crow, the letter, the cryptogram, his roots.
- The burial crow itself, on Gate Town Bridge, carrying the letter he wants.
- The sign he leaves at the Church of Elleh once he's gone.
- His move to Leyndell, mule and all, with a sign left on the Scenic Isle, and the start of his conversation there.
- The second letter, on a pigeon in Leyndell, and the gift he gives you for it. The pigeon stands by the well in the lower city that leads down to the Shunning-Grounds.
- His move under the capital and the reunion there.
- His prayer at the Three Fingers' door, and his death there.
- If you burn the Erdtree before he's done in Leyndell, he skips that stage and goes straight under the capital.

Things worth knowing before you play:

- Play offline, and never take a save that has run the mod online. A save file of its own is the safe way to do that, though it isn't required.
- Don't remove the mod partway through the quest. Once Kalé has left the Church of Elleh, the unmodded game has nowhere to put him, so on that save he and his shop would simply be gone.
- It's built against one version of the game. After a game patch, build it again.
- It replaces `regulation.bin` and the game's common event script, which most large mods replace too. It won't sit alongside them without a merge.
- English only for now. The menu labels I had to add exist only in the English text files, and I haven't checked the other languages.

And two about the quest itself:

- He takes his time at Elleh. Each of his topics there waits for you to rest and come back, and he won't talk about leaving until you've found a site of grace in Liurnia.
- The way down to where he ends up is behind the altar in the Cathedral of the Forsaken, and the game keeps that sealed until you've beaten Morgott. That's the game's rule, not mine.

## What's Recovered and What's Invented

This matters more to me than anything else here, so it's written down in detail:

- [docs/AUDIT.md](docs/AUDIT.md): what survives in the game files, and how I checked.
- [docs/QUEST_DESIGN.md](docs/QUEST_DESIGN.md): the stages of the quest, with every claim labeled recovered, inferred, or invented.
- [docs/DECISIONS.md](docs/DECISIONS.md): the choices I had to make where nothing survives, and the options I turned down.
- [docs/EVENT_FLAGS.md](docs/EVENT_FLAGS.md): every event flag the quest uses.

## Downloading It

The built mod is on Nexus Mods: [Nomad's Burden](https://www.nexusmods.com/eldenring/mods/12028). Unzip it and follow the readme inside. You need [me3](https://me3.help), and the same version of the game the download was built from, which the page and the readme both state.

If your game is a different version, or you want to see how it's put together, build it yourself.

## Building It Yourself

If you'd rather just play it, there's a ready-made download below. To build it, you start from your own copy of the game. This repo holds only what the mod changes, and the build merges that into the game's own scripts, so those have to be unpacked and decompiled on your machine first.

Everything here is Windows and PowerShell.

### What You Need

- Elden Ring on Steam, current version.
- These tools, each in its own folder under one tools folder:

| Tool | Version I use | Folder name must start with |
|---|---|---|
| [UXM Selective Unpack](https://github.com/Nordgaren/UXM-Selective-Unpack) | 2.4.2.0 | (run by hand, any name) |
| [WitchyBND](https://github.com/ividyon/WitchyBND) | 3.0.0.1 | `WitchyBND` |
| [DarkScript3](https://github.com/AinTunez/DarkScript3) | 3.6.3 | `DarkScript3` |
| [esdtool](https://github.com/thefifthmatt/ESDLang) | 0.5.1 | `esdtool` |
| [me3](https://me3.help) | 0.13.0 | (installed anywhere) |

DarkScript3 and esdtool target .NET 6. If you only have a newer .NET runtime, the environment variables in the commands below get them running.

### 1. Unpack the Game

Run UXM Selective Unpack on `eldenring.exe` and unpack `event`, `script`, `map`, and `msg`. Don't patch the executable. me3 doesn't need it.

### 2. Decompile the Vanilla Scripts

The build expects two sets of decompiled vanilla scripts under `dumps\`, which Git ignores. From the repo folder, with your own paths filled in:

```powershell
$Game  = "C:\Path\To\ELDEN RING\Game"
$Tools = "C:\Path\To\Tools"
$Repo  = (Get-Location).Path

# Event scripts. Run this from PowerShell, not Git Bash: Git Bash mangles /cmd.
$env:DOTNET_ROLL_FORWARD = "Major"
& "$Tools\DarkScript3\DarkScript3.exe" /cmd -decompile -game er -indir "$Game\event" -outdir "$Repo\dumps\event" | Out-Host

# Kalé's talk script. esdtool has to be run from its own folder.
$env:DOTNET_ROLL_FORWARD = "LatestMajor"
Push-Location "$Tools\esdtool"
.\esdtool.exe -er -basedir $Game -i "$Game\script\talk\m60_00_00_00.talkesdbnd.dcx" -f t800006000 -writepy "$Repo\dumps\talk\py\%e.py"
Pop-Location
```

Adjust the two tool folder names to whatever yours are called. When it's done you should have `dumps\event\common.emevd.dcx.js` (among several hundred others) and `dumps\talk\py\t800006000.py`.

### 3. Build

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1 -GameDir $Game -ToolsDir $Tools
```

The result lands in `mod\`. The script stops with an error if any step fails to produce its file.

One thing you may see in the output: WitchyBND refuses to repack `regulation.bin` when the game is newer than the last version it was told about. The build handles that by working from a private copy of the tool under `.build_tmp\`, and it checks that every param table it touches survives a round trip untouched before it changes anything. Your installed WitchyBND is left alone.

Add `-Test` to include a couple of test shortcuts: in Liurnia and Leyndell, Kalé's menu gains an entry that sends him back to Elleh and resets the quest, several graces along the route are unlocked, the Academy of Raya Lucaria counts as discovered, the map shows unnamed markers where the birds stand and where Kalé sits in Leyndell, and nothing in Leyndell or under the capital can hurt you. The full list is at the end of [docs/EVENT_FLAGS.md](docs/EVENT_FLAGS.md). A normal build leaves them out.

### 4. Play

```powershell
me3 launch --game eldenring --package "$Repo\mod" --savefile NomadsBurden.sl2
```

The build includes a changed `regulation.bin`, which me3 picks up from the same folder. me3 blocks online play by default. Leave it that way, and never take a modded save online.

`--savefile` keeps the mod on its own save file, away from your real one. It's optional: leave it off and the game opens on your normal save, with your characters and settings. If you go that way, back up `ER0000.sl2` first, and remember that a character whose Kalé has left Elleh needs the mod from then on.

### 5. Package It (Optional)

```powershell
powershell -ExecutionPolicy Bypass -File .\package.ps1 -GameDir $Game -ToolsDir $Tools
```

This runs a normal build and packs the result into `dist\NomadsBurden-<version>.zip`, with a me3 profile and a readme for whoever unzips it. The zip is tied to the game version it was built from, and the readme inside says which.

## How the Sources Are Laid Out

```
src/
  event/          Event script changes (MattScript). Only the events this mod adds or replaces.
  talk/<map>/     Talk script changes (ESDLang). Only the routines this mod adds or replaces.
  msg/<family>/   Text changes. Only the entries this mod adds or changes, per message file.
  map/<map>/      Map changes: one XML file per added or changed entity, in WitchyBND's layout.
  param/          Param changes. Only the rows this mod adds or changes, per param table.
docs/             The audit, the design, the decisions, the flags.
scripts/          One-off helpers from the audit.
build.ps1         Merges src into the vanilla files and compiles the lot into mod/.
package.ps1       Builds, then packs mod/ with a me3 profile and a readme into dist/.
package/          The profile and readme that go into that zip.
```

No game files are in this repo, and none should be. Where a source file replaces one of the game's own events or routines, that one piece appears here with the changes in it. Everything else stays on your disk.

## License

My own work here, meaning the build script, the changes under `src/`, and the docs, is under the [MIT License](LICENSE). Take it, fix it, carry it on. That's the whole point of doing this in the open.

The license can't cover what isn't mine. Elden Ring, its text, its voices, and its scripts belong to FromSoftware and Bandai Namco, including the pieces of their scripts that show up in these files with my changes in them.

What changed in each version is in [CHANGELOG.md](CHANGELOG.md).
