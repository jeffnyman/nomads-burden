# Asset Audit: What's Actually Left of Kalé's Quest

Before writing a single line of mod code, I wanted an honest answer to one question: is there enough of Merchant Kalé's cut questline still sitting in the game to *restore* it, or would I really be writing fan fiction with his face on it?

The short answer is that it's all there. The subtitles, the voice recordings, the dialogue logic, and even some of the world events survived. What got removed is the wiring: the bits that put Kalé in the right place at the right time and move him from one stage to the next.

This document is the evidence for that claim, along with exactly which tool told me what, so anyone can check my work.

Everything here was verified on 2026-12-15 against `eldenring.exe` file version 2.7.2.0, with the Shadow of the Erdtree data present. If the game patches, treat all of it as needing a recheck.

## The Verdict, Layer by Layer

| Layer | Status | Where it lives |
|---|---|---|
| Subtitles | Present, complete | `TalkMsg.fmg` inside the `menu` message bundles |
| Voice recordings | Present, 161 lines, confirmed by ear | `sd\sd.bdt`, voice bank `vc800` |
| Dialogue-to-voice table | Present, 158 rows, 3 voiced lines without a row | `TalkParam` in `regulation.bin` |
| Dialogue logic | Present as unreachable code, four cut stages | Talk scripts `t800006000`, `t800001100`, `t800003500` |
| World events | Partly present, some still running, some never started | `common`, `m11_00_00_00`, `m35_00_00_00` event scripts |
| Character placements | Missing outside the Church of Elleh | Map files |
| Stage transitions | Missing | Nowhere, which is the problem |

So this is a restoration. The acting, the writing, and most of the logic are FromSoftware's. What I have to supply is placement and plumbing.

## Tools, and What Each One Was Used For

| Tool | Version | What I used it for |
|---|---|---|
| UXM Selective Unpack | 2.4.2.0 | Unpacking `event`, `script`, `msg`, `map\mapstudio`, `param`, and `sound` from the game archives into loose files. Its `EldenRingDictionary.txt` also served as the list of every file path in the archives. |
| WitchyBND | 3.0.0.1 | Unpacking the message bundles into `.fmg.xml`, `regulation.bin` into `.param` files and those into XML, the `.talkesdbnd.dcx` bundles into loose `.esd` files, and `.msb.dcx` map files into one XML file per entity. |
| esdtool (ESDLang) | 0.5.1 | Decompiling the talk scripts into readable Python-like source, and compiling them back. |
| DarkScript3 | 3.6.3 | Decompiling all 589 event scripts into MattScript, and compiling them back. |
| Smithbox | 3.0.0 | I never launched it for this audit. I used the Wwise name lists it ships with (`Assets\SOUND\Wwise\Events.txt` and `Media.txt`) to map voice IDs to audio file IDs. |
| `scripts/extract_sd.py` | in this repo | Extracting voice files straight from the sound archives, because UXM wouldn't. More on that below. |
| vgmstream-cli | r2168 | Converting the extracted `.wem` files to `.wav` so I could listen to them. |

A few things about these tools cost me time, so here they are for the next person:

- **WitchyBND** needs `--passive` when run from a script. Without it, it crashes at the "press any key" prompt. `--recursive` unpacks the files inside a bundle in the same pass.
- **esdtool** has to be run from its own folder, because it looks for its `dist` directory relative to where you are. It targets .NET 6. If you only have newer runtimes, set `DOTNET_ROLL_FORWARD=LatestMajor`.
- **DarkScript3** has a command line: `DarkScript3.exe /cmd -decompile -game er -indir DIR -outdir DIR` (and `-compile` for the other direction). It also targets .NET 6, and `DOTNET_ROLL_FORWARD=Major` gets it running. Don't launch it from Git Bash: the shell rewrites `/cmd` into a file path and you get the editor window instead of a command-line run. Compiling any map script needs `common_func.emevd.dcx.js` in the same input folder.
- **UXM** listed the voice files happily and reported no errors, but never wrote a single one to disk. `Game\sd` still contained only the four archive files after three attempts. I don't know why.

## Subtitles

**Tool:** WitchyBND on `msg\engus\menu.msgbnd.dcx` and `menu_dlc02.msgbnd.dcx`.

Kalé's lines occupy IDs `800001000` through `800072050` in `TalkMsg.fmg`. There are 161 real lines in that range (the rest of the IDs are `%null%` padding). Lines are grouped into conversations by the first six digits.

The conversations nobody has ever heard in the shipped game tell a complete story:

| Conversations | What happens |
|---|---|
| 800011, 800013, 800014 | Kalé says he's moving on, asks if you've heard of the Great Caravan, and explains that his people once had a home |
| 800030 to 800036 | He has set up shop somewhere new. He asks about a burial crow carrying a letter, buys it from you, finds "a cryptogram of my people" in it, and talks about wanting to know his roots |
| 800050 to 800053 | He's set up again. The cryptogram points "underneath the capital." You bring him a second letter, he works out that a well leads down there, and he gives you a gift |
| 800054 to 800057 | "Did you see? What they did to my ancestors? The whole clan, buried alive." He stops trading and wants nothing more to do with the Tarnished |
| 800058, 800059 | He notices you've inherited the flame of frenzy, and realizes that's what he needs |
| 800070 | His prayer to the Three Fingers |
| 800071, 800072 | "The frenzied flame...burned me... I was not... a suitable home." |

One thing worth knowing for later: `menu_dlc02.msgbnd.dcx` contains the base game's files, the `_dlc01` files, and the `_dlc02` files all together, and its copy of `TalkMsg.fmg` is byte-for-byte identical to the one in `menu.msgbnd.dcx`. I have not yet confirmed which bundle the game actually reads at runtime. That matters the moment I change any text.

There are also seven lines in conversations 800100 and 800101 ("Are you offering that drink to me?"). Those have no voice rows and no recordings in Kalé's bank, and they're referenced by a different merchant script. I'm treating them as not part of this quest.

## Dialogue-to-Voice Table

**Tool:** WitchyBND on `regulation.bin`, then again on `TalkParam.param`.

A talk script never plays a subtitle or a sound directly. It asks for a talk ID, and `TalkParam` turns that into a message ID and a voice ID. Kalé has 158 rows here (`80000100` through `80007205`), and in every one the voice ID equals the message ID.

Three voiced lines have no row, which means no script can currently play them:

| Message ID | Line |
|---|---|
| 800033010 | "And I was willing to pay whatever was needed. Your reward, as promised." |
| 800051010 | "I think it's pointing underneath the capital." |
| 800058020 | "Your eyes..." |

The middle one looks like an alternate take: row `80005101` plays `800051020`, "I think it's pointing *here*, underneath the capital," which only makes sense if he's standing in Leyndell when he says it.

## Voice Recordings

**Tools:** Smithbox's Wwise name lists, UXM's file dictionary, `scripts/extract_sd.py`, vgmstream-cli, and my own ears.

This was the part that nearly ended the project, so here's the whole trail.

1. Smithbox's `Media.txt` lists the original source file for every sound in the game next to its media ID. Kalé's lines are in there by name, for example `189725153  voice\vc800\v800054000_[2021].wav`. There are 161 entries for voice IDs `800001000` through `800072050`.
2. UXM's `EldenRingDictionary.txt` lists every one of those 161 media IDs as a file in the sound archive, at `/enus/wem/<first two digits>/<id>.wem`. So `v800054000` is `/enus/wem/18/189725153.wem`.
3. UXM would not extract them. So I wrote `scripts/extract_sd.py`, which reads `sd.bhd` and `sd.bdt` directly. The archive header is RSA-encrypted and the public keys are embedded in UXM's executable, so the script reads them from there.
4. All 161 files came out with valid audio headers. vgmstream-cli converted them to WAV.
5. I listened. It is Kalé, saying the lines in the subtitles.

One recording exists for every one of the 161 subtitle lines, including the three that have no `TalkParam` row and the five conversations no script references.

To reproduce the extraction of a single line:

```
python scripts/extract_sd.py --game "<Game folder>" --uxm "<UXM exe>" --out dumps\sd /enus/wem/18/189725153.wem
vgmstream-cli.exe -o v800054000.wav dumps\sd\enus\wem\18\189725153.wem
```

## Dialogue Logic

**Tool:** esdtool on `script\talk\m60_00_00_00.talkesdbnd.dcx`, `m11_00_00_00.talkesdbnd.dcx`, and `m35_00_00_00.talkesdbnd.dcx`.

This is where it got interesting. Kalé has three talk scripts:

| Script | Bundle | Used by |
|---|---|---|
| `t800006000` | `m60_00_00_00` (overworld) | Kalé at the Church of Elleh |
| `t800001100` | `m11_00_00_00` (Leyndell) | Nothing |
| `t800003500` | `m35_00_00_00` (Subterranean Shunning-Grounds) | Nothing |

The three are nearly identical, about 1,640 lines each once decompiled. The two orphans existing at all, in exactly the two maps the cut story goes to, is a strong hint about where he was meant to stand.

A note on routine names before I use them: esdtool numbers the routines in each script by itself, and it numbered the copies differently. The names below are the ones in the live script, `t800006000` (`t800001100` matches it). In `t800003500` the same routines are numbered 37 lower, so the live script's `x44` is `x7` over there.

Inside each script, the top-level conversation routine (`x37`) checks one flag (`4705`) and runs the Church of Elleh conversation. Right after it sit four more branches that esdtool marks as "Unused": states that exist in the machine but that nothing transitions into. Each one is a complete stage, with greetings, a shop menu, topic tracking, and farewells:

| Branch | Stage | What's in it |
|---|---|---|
| `x44` | Liurnia | Greeting for a new location, the burial crow request, selling him the letter for 2,000 runes, the cryptogram and "my roots" conversations, and "I'll be packing up shop again" |
| `x45` | Leyndell | Greeting, the cryptogram pointing under the capital, a second letter hand-in, the well conversation, and a gift |
| `x46` | Shunning-Grounds | The buried-clan speech and the refusal to trade, or, if you already carry the Frenzied Flame, his reaction to that |
| `x47` | Shunning-Grounds | His dying lines |

A separate routine (`x76`) plays the Three Fingers prayer on a loop whenever you come within range of him, and it's tied to stage flag `4709`.

How do I know the Liurnia stage is Liurnia? The flags it uses are all in the `1037429xxx` range. Flag numbers for the overworld encode the map tile, and `m60_37_42_00` is "Liurnia of the Lakes - Scenic Isle, Laskyar Ruins" in DarkScript3's map name list. The same logic puts the `11009xxx` flags in Leyndell and the `35009xxx` flags in the Shunning-Grounds.

The developers left some scaffolding in place, which tells me these stages were cut before they were finished:

- **Stand-in items.** The Liurnia letter hand-in takes a Gold-Pickled Fowl Foot from you. The Leyndell one takes an Exalted Flesh. The real item, "Burial Crow's Letter," exists as goods `8156` and `8181`, and each has its own description. `8156` is "A letter affixed to a graveyard crow's leg. Sought after by Kalé." `8181` is "A letter written about the caravans. It seems to have been sent from the capital underground." That's one letter per hand-in. Both names carry an `[ERROR]` prefix and nothing hands them out.
- **Blank menu labels.** The talk-menu entries for the cut topics (`28000008` through `28000013`) are empty strings. Five more labels the scripts ask for don't exist at all: `28000000` and `28000001` (the two "hand over the letter" menu entries), `28001001` and `28001002` (their confirmation prompts), and `28001003` (your one possible answer to "Where...did you find this letter?").
- **A stand-in line.** If you already carry the Frenzied Flame when Kalé is dying, the script plays his Mistwood wolf line from the Church of Elleh. The unreferenced conversation 800072 ("Dear Lord, Lord of Chaos...") is the obvious fit for that slot.
- **A placeholder gift.** "It's not from my usual stock, but something rather more special" awards item lot `100420`, which is a Glowstone.
- **Borrowed shops.** The Liurnia stage opens shop rows `100625` to `100649` and the Leyndell stage opens `100650` to `100674`. In the shipped game those rows belong to the Liurnia merchant and the Weeping Peninsula isolated merchant.

Five conversations are referenced by no script at all: 800011, 800013, 800014, 800016, and 800072. The first three are Kalé announcing he's leaving Elleh and bringing up the Great Caravan, which is exactly the setup the rest of the quest needs. 800016 is a two-line version of the Blaidd introduction ("Oh, by the way. There's someone you should meet.").

One gate in the Liurnia stage is worth calling out. The "I'll be packing up shop again" topic only appears once flag `62200` is on, and `WorldMapPointParam` says that's the flag for discovering the Academy of Raya Lucaria on the map. So the developers tied Kalé leaving Liurnia to how far you'd explored.

## World Events

**Tool:** DarkScript3 on the whole `event` folder.

DarkScript3 preserves the developers' own event names as comments, in Japanese with an English translation. Searching for Kalé's NPC number (`NPC800`) turns up leftovers in four files.

**`common`, event `4719`: "Kalé, character state transition."** This is the event that owns his flags. `4700` to `4704` are his alive, hostile, and dead states. `4705` to `4719` are his quest stage. In the shipped game it only ever turns on `4705` (at Elleh) or `4717` (asleep while Ranni is at the church, judging by an event named "wake up because Ranni is gone"). Turning on `4718` makes it run again.

**`m11_00_00_00`, event `11003725`: "wants to go under the royal capital."** It shows a character with Entity ID `11000705` while stage flag `4707` is on, and hides it otherwise. This event is still started every time Leyndell loads, along with the standard hostility and death handlers for that character. The character itself doesn't exist in the map.

**`m35_00_00_00`, events `35003710` to `35003715`.** Six of them:

| Event | Developer's name |
|---|---|
| `35003710` | Reunion under the royal capital |
| `35003711` | Praying to the Three Fingers |
| `35003712` | Dies in the grip of the Three Fingers |
| `35003713` | Reunion under the royal capital, real-time transition |
| `35003714` | In front of the Three Fingers, real-time transition |
| `35003715` | Dies in the grip of the Three Fingers, death execution |

The first three have been gutted down to "hide the character." The last three still have their logic, and they check stage flags `4708` through `4710`. None of the six is started by the map. The map's setup event does still name the three characters they were for: it marks Entity IDs `35000710`, `35000711`, and `35000712` as not loaded, right alongside characters that exist.

**`m60_43_37_00` (Agheel Lake North), events `1043373700` to `1043373707`: "Red-Eyed Merchant 1."** These carry the `NPC800` label without Kalé's name, and they look like an older idea for him: a merchant on the road by Agheel Lake who plays his instrument. They use Kalé's own state flags (`4700` to `4703`) for a character with Entity ID `1043370700`, and they only show him while stage `4705`, `4706`, or `4707` is on. They're all still started by the map. The character isn't in the map file, but five patrol routes named `walk_route_c3200` are, now used by a mounted patrol. I'm not restoring this. It matters because it's the only place `4706` is mentioned anywhere, and it groups `4705` through `4707` as the stages where Kalé is an ordinary traveling merchant.

Putting the talk scripts and events together, my reading of the stage flags is:

| Flag | Stage | Confidence |
|---|---|---|
| `4705` | Church of Elleh | Certain, it's the live one |
| `4706` | Liurnia | Medium. It's the gap in the sequence, and the Agheel Lake leftovers group it with `4705` and `4707` |
| `4707` | Leyndell | High. The Leyndell event waits on it |
| `4708` | Shunning-Grounds, reunion | Medium. Inferred from event order |
| `4709` | Shunning-Grounds, praying | High. The prayer routine in the talk script is tied to it |
| `4710` | Shunning-Grounds, dying | Medium. Inferred from event order |

I found no Kalé event of any kind in the Liurnia tile.

One loose thread: the Leyndell event turns off flag `1042369283`, which is a Church of Elleh flag by its number. Nothing else in the game mentions it.

## Map Placements

**Tool:** WitchyBND on `m60_42_36_00.msb.dcx`, `m11_00_00_00.msb.dcx`, and `m35_00_00_00.msb.dcx`.

Kalé exists in exactly one place: `c3200_9000` in `m60_42_36_00`, with Entity ID `1042360710` and talk script `800006000`.

Neither Leyndell nor the Shunning-Grounds contains a `c3200` character, a character with Entity ID `11000705` or `35000710` to `35000712`, or anything pointing at the two orphaned talk scripts.

The Liurnia tile, `m60_37_42_00`, does have something. Its list of disabled placements holds a `c3200` merchant and his `c3210` mule, sitting together at roughly X -88.7, Y 247.9, Z 31.3. The merchant uses talk script `801156000` and the generic "Nomadic Merchant" character row. That talk script belongs to the Liurnia merchant you can actually meet, who is placed in the next tile over (`m60_38_41_00`) and sells from shop rows `100625` to `100649`, the same rows Kalé's Liurnia stage opens. My reading: Kalé's Liurnia stop was handed to a generic merchant when the quest was cut, and this disabled pair marks a spot one of them once stood. It's the only positional hint I have for any of the three cut locations.

A pleasant surprise here: WitchyBND unpacks a map into a folder with one XML file per entity. That means map changes can live in this repo as readable text instead of as a binary blob.

## What Has to Be Built

Here's the gap between "the assets exist" and "you can play the quest":

1. **Stage dispatch.** Reconnect the four unused branches in the talk script to stage flags.
2. **Stage transitions.** Something has to move Kalé from Elleh to Liurnia to Leyndell to the Shunning-Grounds. The developers' version of this is gone, apart from the two Shunning-Grounds transitions.
3. **Character placements.** Three new locations, with positions I have to choose.
4. **The letter.** Give the Burial Crow's Letter a real name, put it in the world (twice, apparently), and swap out the stand-in items.
5. **Menu labels.** Six talk-menu entries need text.
6. **Shops.** Decide whether Kalé's later shops share the rows that two other merchants now use, or get their own.
7. **The gift.** Decide what "something rather more special" is.
8. **Five unreferenced conversations and three rowless lines.** Wire them in where they obviously belong.

## What I Still Don't Know

- Where exactly Kalé stood in Leyndell and the Shunning-Grounds. For Liurnia there's one hint, the disabled merchant placement described above.
- What was supposed to trigger each stage change. The dialogue has hints ("I'll leave a sign that shows where I've gone") but no logic survives.
- Where the burial crow and its letter were meant to be found.
- Which message bundle the game loads at runtime.
- Which flag ranges the game saves. Every flag the leftover code uses sits in a range that vanilla events also use, so I expect they persist, but I haven't proven it.
- Whether the prior mod (Nexus mod 9244, now hidden and never open sourced) made the same choices I'm about to. I'm not going to find out, so this is a clean-room effort.

Flag-level detail is in [EVENT_FLAGS.md](EVENT_FLAGS.md). What I plan to do about the gaps is in [QUEST_DESIGN.md](QUEST_DESIGN.md).
