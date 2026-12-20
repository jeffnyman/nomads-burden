# Event Flags

Every event flag this project touches gets a row here, so nothing I add collides with a vanilla quest.

Most of what's below is flags the shipped game already references in Kalé's leftover talk scripts and events. The handful the mod adds are in their own table at the end. How I found them is covered in [AUDIT.md](AUDIT.md).

"Set By" and "Checked By" name vanilla code, as decompiled on 2026-12-15:

- **talk** means Kalé's talk script, followed by the routine name esdtool assigned in the live script, `t800006000`. The unused copy `t800001100` uses the same names. The unused copy `t800003500` numbers the same routines 37 lower (`x44` here is `x7` there).
- **event** means an event script, followed by the file and event ID.
- "Purpose" is my reading of the code. Where I'm guessing, I say so.

## Character State and Quest Stage

These belong to `common` event `4719`, which the developers named "Kalé, character state transition."

| Flag ID | Purpose | Set By | Checked By |
|---|---|---|---|
| 4700 | Kalé is alive and friendly | event `common` 4719 | events in `m60_42_36_00`, `m11_00_00_00` |
| 4701 | Kalé is hostile | standard NPC handlers | events in `m60_42_36_00`, `m11_00_00_00` |
| 4702 | Kalé is hostile (second state, exact meaning unverified) | standard NPC handlers | event `m11_00_00_00` 11003725 |
| 4703 | Kalé is dead | standard NPC handlers | talk `x24`, `x76`; event `m35_00_00_00` 35003715 |
| 4704 | End of the state range | event `common` 4719 (cleared) | |
| 4705 | Stage: Church of Elleh | event `common` 4719 | talk `x37`, `x42`; events in `m35_00_00_00`, `m60_43_37_00` |
| 4706 | Stage: Liurnia (inferred) | nothing in the shipped game; this mod, in event `common` 4719 | events `m60_43_37_00` 1043373700, 1043373703, 1043373705 |
| 4707 | Stage: Leyndell | nothing in the shipped game; this mod, in event `common` 4719 | event `m11_00_00_00` 11003725; events in `m60_43_37_00`; talk `x52` |
| 4708 | Stage: Shunning-Grounds, reunion (inferred) | nothing in the shipped game; this mod, in event `common` 4719 | event `m35_00_00_00` 35003713 |
| 4709 | Stage: Shunning-Grounds, praying to the Three Fingers | nothing in the shipped game; this mod, in event `common` 4719 | talk `x42`; event `m35_00_00_00` 35003713 |
| 4710 | Stage: Shunning-Grounds, dying (inferred) | nothing in the shipped game; this mod, in event `common` 4719 | events `m35_00_00_00` 35003713, 35003714 |
| 118 | The capital has burned. Vanilla: set by `common` event 900 after the Erdtree is set alight, when Leyndell becomes the Ashen Capital. This mod only reads it | event `common` 900 | event `common` 4719; event `m35_00_00_00` 35003718 |
| 4717 | Asleep at Elleh while Ranni is present | event `common` 4719 | talk `x42`; events in `m60_42_36_00` |
| 4718 | Request: re-run the state transition event | events in `m60_42_36_00`, `m35_00_00_00`, `common` | event `common` 4719 |

## Church of Elleh (Live in the Shipped Game)

Listed so the restoration doesn't break them. This is not the complete set of `1042369xxx` flags, only the ones Kalé's talk script uses.

| Flag ID | Purpose | Set By | Checked By |
|---|---|---|---|
| 1042369308 | First greeting has played | talk `x49` | talk `x49` |
| 1042362712 | Already greeted during this visit | talk `x48` | talk `x49`, `x59`, `x66` |
| 1042369309, 1042369310, 1042369311 | Counts shop visits, up to three | talk `x54` | talk `x52`, `x59` |
| 1042362713 | Shop visit already counted this session | talk `x54` | talk `x54` |
| 1042369306, 1042369307, 1042369314 | Tracks whether you bought the Crafting Kit after his recommendation | talk `x51` | talk `x57` |
| 1042369313, 1042369315, 1042369317 | "About Kalé" topics one, two, and three have been heard | talk `x55` | talk `x56` |
| 1042362714 | Heard a topic during this visit. Vanilla: set by topic one, and holds topic two back until you've rested. This mod also sets it on topic three and on the Great Caravan conversation, so each of his two new topics waits for a rest | talk `x55` | talk `x56` |
| 1042369319, 1042369321, 1042369322 | Which "About Kalé" topic the menu offers next | talk `x56` | talk `x51`, `x55` |
| 1042369320, 1042369325 | Menu offers "About the howling in Mistwood" or "About Blaidd" | talk `x80` | talk `x51`, `x81` |
| 1042369328, 1042369329 | The Mistwood and Blaidd topics have been heard | talk `x81` | talk `x80` |
| 1045379205, 1045379206 | Blaidd's state in Mistwood (owned by another quest) | not Kalé's code | talk `x80` |
| 60830 | Finger Snap gesture awarded | talk `x81` | talk `x81` |
| 1042369303, 1042362710, 1042362711, 1042362715, 1042362716 | Reactions to being attacked | talk `x40`, `x77`, `x78`, `x79` | same |
| 1042369414 | Paired with `4705` to put Kalé to sleep for Ranni's visit | event `common` (near line 6627) | event `common` 4719 |

## Liurnia Stage (Unused)

Tile `m60_37_42_00`, Scenic Isle and Laskyar Ruins. Only the talk script references these.

| Flag ID | Purpose | Set By | Checked By |
|---|---|---|---|
| 1037429255 | First greeting at this location has played | talk `x59` | talk `x59` |
| 1037429256 | Letter sold to Kalé | talk `x62` | talk `x64` |
| 1037422710 | Letter was sold during this visit | talk `x62` | talk `x64` |
| 1037429258 | Did business this visit (picks the farewell line) | talk `x62` | talk `x71` |
| 1037429260 | Heard the burial crow request | talk `x61` | nothing |
| 1037429261 | Heard the cryptogram conversation | talk `x61` | talk `x64` |
| 1037429262 | Heard the "my roots" conversation | talk `x61` | talk `x64` |
| 1037429263 | Heard "I'll be packing up shop again" | talk `x61` | nothing in the shipped game; this mod uses it as the request to move him to Leyndell (event `common` 4719, events `m60_37_42_00` 1037423722 and `m11_00_00_00` 11003726) |
| 1037429264, 1037429265, 1037429266, 1037429267 | Which topic the menu offers next | talk `x64` | talk `x60`, `x61` |
| 62200 | Academy of Raya Lucaria discovered on the map (`WorldMapPointParam` row `140000`). Gates the "packing up shop" topic | the map system | talk `x64` |

`1037429260` and `1037429263` are set and never read. My guess is that they were meant to drive the two things the dialogue promises: the crow appearing, and Kalé leaving for Leyndell.

## Leyndell Stage (Unused)

| Flag ID | Purpose | Set By | Checked By |
|---|---|---|---|
| 11009301 | Hostility bookkeeping for character `11000705` | standard NPC handlers in `m11_00_00_00` | same |
| 11009305 | First greeting at this location has played | talk `x66` | talk `x66` |
| 11009306 | Second letter handed over | talk `x68` | talk `x73` |
| 11009307 | Heard the well conversation and received the gift | talk `x69` | talk `x73` |
| 11009309 | Did business this visit (picks the farewell line) | talk `x68` | talk `x72` |
| 11009310 | Heard "it's pointing here, underneath the capital" | talk `x70` | talk `x73` |
| 11009311, 11009312 | Which topic the menu offers next | talk `x73` | talk `x67`, `x70` |
| 11009315 | Shows the developers' message "Seek the western edge of the main road" in Leyndell. Nothing in the shipped game sets it. This mod keeps it off while he sits there and turns it on once he has gone underground | event `common` 4719; event `m35_00_00_00` 35003713 | the message's map entry in `m11_00_00_00` |
| 1042369283 | Unknown. A Church of Elleh flag by its number, mentioned nowhere else | event `m11_00_00_00` 11003725 (cleared) | nothing found |

## Shunning-Grounds Stage (Unused)

| Flag ID | Purpose | Set By | Checked By |
|---|---|---|---|
| 35000500 | You carry the Frenzied Flame. Vanilla, owned by the Three Fingers encounter | event in `m35_00_00_00` | talk `x46`, `x47`; several vanilla events |
| 35009254 | Heard his reaction to your Frenzied Flame | talk `x75` | talk `x75`; event `m35_00_00_00` 35003714 |
| 35009255 | Heard the buried-clan speech | talk `x74` | talk `x74`; event `m35_00_00_00` 35003714 |
| 35009256 | Heard "I think it's time we parted ways" | talk `x74` | talk `x74` |
| 35009257 | Heard his apology | talk `x74` | talk `x74` |
| 35002710 | Three Fingers prayer is currently playing | talk `x76` | talk `x76` |
| 35009250 | Set by the "in front of the Three Fingers" transition, a moment after `35009261`. Purpose unverified | event `m35_00_00_00` 35003714 | nothing found |
| 35009261 | Request: move him to the door to pray. The developers set it and read it nowhere; this mod reads it, and also sets it when the Shunning-Grounds load after his reunion speech | events `m35_00_00_00` 35003714, 35003719 | event `common` 4719 |
| 35009270 | Dying lines have played. This mod hands it to the developers' death event as its lost argument | talk `x47` | event `m35_00_00_00` 35003715 |

## Flags This Mod Adds

I haven't pinned down the exact ranges the game writes to the save file. What I've done instead is allocate each new flag right beside flags the developers use for the same kind of job in the same map tile: saved conversation progress sits in the `...9xxx` block, and things that only matter until the next reload sit in the `...2xxx` block. The stage change these drive did survive a warp and a reload in testing.

| Flag ID | Purpose | Set By | Checked By |
|---|---|---|---|
| 1042369330 | Heard the Great Caravan conversation at Elleh | talk `x55` | talk `x56` |
| 1042369331 | Heard the departure notice at Elleh. This is the request to move him to Liurnia | talk `x55` | talk `x56`; event `common` 4719; event `m60_37_42_00` 1037423721 |
| 1042369333 | Menu selector: offer the Great Caravan conversation | talk `x56` | talk `x51`, `x55` |
| 1042369334 | Menu selector: offer the departure notice | talk `x56` | talk `x51`, `x55` |
| 1037429251 | Kalé in Liurnia: hit counter for turning hostile | common event 90005703, 90005704 | same |
| 1037429252 | His mule in Liurnia: the same | common event 90005703, 90005704 | same |
| 1037422715 | Mule in Liurnia was hit, play Kalé's reaction | common event 90005728 | nothing yet |
| 1037422716 | Suppresses that reaction | nothing yet | common event 90005728 |
| 11009316 | His mule in Leyndell: hit counter for turning hostile | common event 90005703, 90005704 | same |
| 11002716 | Mule in Leyndell was hit, play Kalé's reaction | common event 90005728 | nothing yet |
| 11002717 | Suppresses that reaction | nothing yet | common event 90005728 |
| 1042369335 | Kalé has reached Liurnia. Shows his sign at the Church of Elleh, and stays on for good so the sign outlasts his later moves | event `common` 4719 | the sign's map entry in `m60_42_36_00` |
| 1037429250 | Kalé has reached Leyndell. Shows his sign on the Scenic Isle | event `common` 4719 | the sign's map entry in `m60_37_42_00` |
| 11007775 | The second letter has been taken from the pigeon by the well. Pickup flag of item lot `11000775` | the item lot | event `m11_00_00_00` 11003727 |
| 11007776 | Kalé's gift has been received. Pickup flag of item lot `100420`, replacing the placeholder's `400042` | the item lot | the item lot |
| 35009258 | Request: move him under the capital. First argument of event `35003713`. This mod also sets it when Leyndell loads after the well conversation | event `m35_00_00_00` 35003713; event `m11_00_00_00` 11003728 | event `common` 4719 |
| 35009252 | Kalé under the capital: hit counter for turning hostile | common event 90005703, 90005704 | same |
| 35009253 | Kalé praying at the door: the same | common event 90005703, 90005704 | same |
| 35009259 | You have been close enough to hear him pray. The developers' own prayer flag (`35002710`) is cleared on every pass, so this is the one that lasts | talk `x76` | event `m35_00_00_00` 35003716 |
| 35009260 | Request: move him from praying to dying. Set when the Shunning-Grounds load after `35009259` | event `m35_00_00_00` 35003716 | event `common` 4719 |
| 1038437200 | The Burial Crow's Letter has been taken from the crow. It's the pickup flag of item lot `1038430200`, numbered like the other pickups in that tile | the item lot | event `m60_38_43_00` 1038432380 |

Two more exist only in test builds (`build.ps1 -Test`) and are stripped from a normal one:

| Flag ID | Purpose | Set By | Checked By |
|---|---|---|---|
| 1042369332 | Test menu "Go back": return him to Elleh, reset the Liurnia and Leyndell stages, take the letter back, and put the crow back | talk `x60`, `x67` | event `common` 4719 |
| (label `21020005`) | Not a flag: in a test build Kalé's Leyndell menu has a "Receive equipment of champions" entry that hands over the second letter | talk `x67` | |
| 1042369336 | One-time repair for my test save: brings him back if an early build dropped him down the shaft | event `common` 4719 | same |
| 1042369337 | One-time reset for my test save: forgets what he has said in the reunion, so the flame can be taken before he heads for the door | event `m35_00_00_00` 35003717 | same |

A test build also switches on three of the game's own flags: `76222`, the Gate Town Bridge grace, so the crow is one warp away; `71104`, the Avenue Balcony grace in Leyndell, so he is too; and `62200`, the Academy of Raya Lucaria's map discovery, which his last Liurnia topic waits for. Under the capital it switches on the Cathedral of the Forsaken and Frenzied Flame Proscription graces (`73500`, `73504`), counts the cathedral's boss as beaten (`35000800`), and opens Morgott's seal (`35000504`). In Leyndell it also switches on the Lower Capital Church grace (`71103`) and clears `11007775` on every load, so the pigeon is always back. The player can't be hurt in Leyndell or under the capital.
The mod also now sets stage flags `4706` through `4710` (see the first table), which the shipped game never does.

The area in front of the Three Fingers' door that event `35003714` watches is a map point this mod adds, entity `35002715`.

His mule in Leyndell is entity `11000706`. A new event, `11003729` in `m11_00_00_00`, shows it for as long as he's there.
