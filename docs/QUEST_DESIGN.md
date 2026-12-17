# Quest Design: Kalé's Stages and What Moves Him

The [audit](AUDIT.md) established that Kalé's cut quest survives as assets and unreachable logic. This document is the next step: the exact sequence of stages, what moves him from one to the next, and which parts of that are FromSoftware's and which are mine.

That last distinction is the whole point of the project, so every claim below carries one of three labels:

- **Recovered** means the shipped game's code or data says so. I can point at the line.
- **Inferred** means the evidence points one way and I'm following it, but nothing states it outright.
- **Invented** means nothing survives and I had to decide. These are the places where this stops being a restoration, so I've kept them as few and as small as I can.

Routine names like `x44` are from the live talk script, `t800006000`. Flag details are in [EVENT_FLAGS.md](EVENT_FLAGS.md).

## The Stages

| Stage flag | Where Kalé is | Talk routine | Label |
|---|---|---|---|
| `4705` | Church of Elleh | `x43` | Recovered. This is the shipped game |
| `4706` | Liurnia, Scenic Isle and Laskyar Ruins tile | `x44` | Dialogue recovered, flag number inferred |
| `4707` | Leyndell | `x45` | Recovered. The Leyndell event waits on this flag |
| `4708` | Shunning-Grounds, the reunion | `x46` | Dialogue recovered, flag number inferred |
| `4709` | Shunning-Grounds, praying to the Three Fingers | `x76` | Recovered. The prayer routine checks this flag |
| `4710` | Shunning-Grounds, dying | `x47` | Dialogue recovered, flag number inferred |
| `4717` | Church of Elleh, asleep during Ranni's visit | none | Recovered. Untouched by this mod |

Why I trust the inferred numbers: the conversation routine `x37` has exactly four unused states after the Elleh one, and they call `x44`, `x45`, `x46`, and `x47` in that order. Four talking stages, four free flags if you skip `4709`. And `4709` is the one stage with no conversation at all: the routine that offers the "Talk" prompt (`x42`) drops the prompt while `4709` is on and runs the prayer instead. The Shunning-Grounds events check `4708` to `4710` as a group, and the Agheel Lake leftovers check `4705` to `4707` as a group. Everything lines up, but only `4705`, `4707`, and `4709` are pinned down by code that names them alone.

The developers' pattern for changing stage is consistent across the game, and I'm keeping it. An event or a conversation sets a "request" flag, then turns on `4718`. That wakes `common` event `4719`, which is the only thing allowed to change the stage flags. It also runs whenever the game loads or you rest at a site of grace. The practical effect is that Kalé never vanishes in front of you. He's simply somewhere else the next time the world reloads.

## Stage by Stage

### Church of Elleh (`4705`)

**Recovered.** Everything he does today: the shop, the three "About Kalé" topics, the Crafting Kit recommendation, the Mistwood howling and Blaidd topics, and the Finger Snap.

**Recovered but unwired.** Three conversations with full voice and no script reference clearly belong here:

- 800013 and 800014: "Have you heard of the Great Caravan?" followed by "...I see, more's the pity. Well, even we had a place to call home, once."
- 800011: "I suppose I shouldn't keep this from you. I'm thinking of moving elsewhere for a time. ... I've done all I can here, in search of the Great Caravan."

**How he leaves: invented, guided by two hints.** No trigger survives. What does survive:

- In Liurnia he greets you one of two ways. If you'd shopped with him three times at Elleh: "I knew leaving the sign would be worth the trouble." Otherwise: "We meet again, I see. It's me, Kalé." So he was meant to leave whether or not you'd gotten to know him, and to leave a sign behind when he did.
- The one stage exit whose gate survives (leaving Liurnia, below) is tied to map discovery, not to a boss.

My proposal:

1. Once you've heard all three "About Kalé" topics, the menu offers the Great Caravan conversation (800013, then 800014).
2. Once you've heard that and have discovered Liurnia, the menu offers the departure notice (800011). I'll use a map discovery flag for this, the same kind of gate the developers used, and pick the exact one during implementation.
3. Hearing the notice sets a request flag. On the next reload, event `4719` moves him to `4706`.
4. If you never talk to him about himself, he never leaves. A player who ignores the quest sees no change from the shipped game.

That last point is deliberate. It costs me the "We meet again, it's me, Kalé" greeting in most playthroughs, since a player who heard three topics has usually shopped with him too. I think that's the right trade. The alternative is Kalé disappearing from the first church in the game for players who never asked.

**Not losing anything when he goes.** His Elleh shop has the Crafting Kit and other early staples, and he's how you meet Blaidd.

- His later shops should be his own, starting from his Elleh stock, so nothing becomes unbuyable. This also settles the shop question from the audit: the rows his cut stages point at now belong to two other merchants, and sharing them would hand him their inventory. **Invented**, and it means new shop rows.
- Before he announces he's leaving, if you don't have the Finger Snap yet, he gives it to you with conversation 800016: "Oh, by the way. There's someone you should meet. If you happen to hear a wolf's howl, make this signal under the source." It's voiced, unreferenced, and reads like it was recorded for exactly this. **Inferred.**
- Ranni's visit puts Kalé to sleep only when he's at Elleh. If he's gone, she simply appears without him. I expect that to work untouched, and it's on the test list.

### Liurnia (`4706`)

**Recovered.** The whole conversation tree in `x44`:

1. A greeting for the new location, then the normal shop.
2. He asks whether you've seen a burial crow with a letter on its claw, and offers to buy it.
3. With the letter in hand, a menu entry lets you sell it to him for 2,000 runes.
4. On a later visit, he tells you it holds "a cryptogram of my people" from wherever the Great Caravan went.
5. Then the conversation about wanting to know his roots.
6. Then, only after you've discovered the Academy of Raya Lucaria on the map: "Once I decipher that cryptogram, I'll be packing up shop again. Don't worry, I'll leave a sign that shows where I've gone."

**How he leaves: inferred.** That last conversation sets flag `1037429263`, and nothing in the game reads it. A flag set at the exact moment he says he's leaving, read by nothing, is a trigger with its other half deleted. I'll have event `4719` move him to `4707` when it's on.

**Needs building.**

- The letter. The script takes a Gold-Pickled Fowl Foot as a stand-in. The real item is goods `8156`, whose description reads "A letter affixed to a graveyard crow's leg. Sought after by Kalé." **Recovered** item, **invented** location. The crow now stands on Gate Town Bridge, a few steps from the grace, and killing it gives you the letter. The bird is the game's carrier pigeon in the variant that has something tied to its leg (`NpcParam` `60720100`), which fits Kalé's "a letter fastened to its claw." The developers left a disabled pigeon in this same tile, down on a ledge below the bridge. I tried that spot first: it's awkward to reach and the bird flies off before you get there, so I moved it up onto the bridge. Once you have the letter the bird stops appearing. Item lot `1038430200`, event `1038432380` in `m60_38_43_00`.
- Where he stands. One hint: a disabled merchant and mule placed in this tile (see the audit). **Inferred** at best.
- The sign he leaves behind. **Recovered** text, **invented** placement. The game carries a message nothing uses: "I'm bound northways for Liurnia. May fate find us doing business again." (`BloodMsg` `7000`). It now sits where he sat at the Church of Elleh and appears once he's in Liurnia. The map entry is a copy of the one the developers left for him in Leyndell, so it shows the same phantom of him.
- Menu labels for the four topics and the hand-in. **Invented** wording, kept as plain as the shipped ones. The developers left the label slots empty or missing, so I filled them:

  | Label | Text | Where it shows |
  |---|---|---|
  | `28000013` | About the burial crow | He asks whether you've seen the crow |
  | `28000008` | About the letter | The cryptogram conversation |
  | `28000009` | About Kalé | His roots. Same wording as his first topic at Elleh |
  | `28000010` | About the cryptogram | He says he'll be packing up again |
  | `28000000` | Sell the Burial Crow's Letter | The hand-in. He buys it, so "sell" |
  | `28001001` | Sell the Burial Crow's Letter? | The confirmation prompt |

  Both letter items also shipped with an `[ERROR]` prefix on their names, which I've removed.
- The letter's icon. **Recovered.** Both letter items point at icon `0`, which shows a placeholder. The game still carries an icon no item uses, `3089`: a rolled sheet tied with a cord and two dark feathers, with a matching large picture. Nothing says in so many words that it belongs to this item, but a feathered letter that nothing else claims is hard to read any other way. Both letters now use it.
- The second line of his thanks. **Recovered.** When you sell him the letter he says "My thanks. I've been wanting to get my hands on this." The next line, "And I was willing to pay whatever was needed. Your reward, as promised." (`800033010`), has a subtitle and a recording but no `TalkParam` row, so it never played. I've added the row (`80003301`). Two other voiced lines without rows, `800051010` and `800058020`, are earlier takes of lines that do have rows, and I've left those out.
- A map marker. **Invented.** Kalé has no marker at the Church of Elleh in the shipped game, but once he moves there's nothing on the map to say where he went. I've given him one at the Scenic Isle, built like the markers of other characters who move: it shows while he's in his Liurnia stage (`4706`) and you've spoken to him there (`1037429255`), and goes away if he dies (`4703`). `WorldMapPointParam` row `82374210`.

### Leyndell (`4707`)

**Recovered.** Event `11003725` in the Leyndell script shows him while `4707` is on and is still started every time the map loads. The conversation tree in `x45`:

1. Greeting: "I knew leaving the sign would be worth the trouble. The shop is all set up."
2. "About the cryptogram from the letter... I think it's pointing here, underneath the capital. But I'm perplexed as to the path to take down there."
3. With the second letter in hand, you give it to him for another 2,000 runes. He asks: "Where...did you find this letter?" You have exactly one answer available.
4. "I can't imagine how it ended up there... But the well might just lead under the capital." He gives you a gift and hopes you'll join him at the Great Caravan.

**How he leaves: inferred from recovered code.** The Shunning-Grounds script has an event named "reunion under the royal capital, real-time transition" (`35003713`). It takes three flags: if the second is on, it sets the first, wakes event `4719`, and sets the third. Its arguments are gone because nothing starts it. The only flag that fits the second slot is `11009307`, set when the well conversation ends. So: once he's told you he's heading down the well, he's there the next time you enter the Shunning-Grounds.

**Built so far.**

- How he gets there. **Inferred.** Hearing "I'll be packing up shop again" in Liurnia sets `1037429263`, a flag nothing reads. Event `4719` now reads it and moves him from `4706` to `4707`, the next time either area loads.
- Where he sits. **Inferred** from the one thing in the whole game's maps named after him: a message entry in Leyndell that reads "Seek the western edge of the main road" (`BloodMsg` `7110`), up on the main avenue a short walk south of the Avenue Balcony grace. He sits on the western side of the road right there, as character `11000705`, the ID the Leyndell event already expects. He uses `NpcParam` `32000134`, a Leyndell row for him that the game carries and never uses, and the talk script `t800001100` the developers left in the Leyndell bundle.
- That message stays hidden while he sits beside it. Next to him it reads oddly, and it makes more sense as the sign he leaves when he moves on. I'm holding it for the next stage.
- The sign he leaves in Liurnia. **Recovered** text, **invented** placement: "I'm bound northways for Leyndell. May fate find us doing business again." (`BloodMsg` `7100`), at the spot where he sat on the Scenic Isle.
- His stock. He keeps the Church of Elleh shop, same as in Liurnia.
- The menu labels, which were empty or missing. **Invented** wording:

  | Label | Text | Used for |
  |---|---|---|
  | `28000011` | About the cryptogram | "It's pointing here, underneath the capital" |
  | `28000012` | About the letter | The well conversation, after the hand-in |
  | `28000001` | Sell the Burial Crow's Letter | The second hand-in |
  | `28001002` | Sell the Burial Crow's Letter? | The confirmation prompt |
  | `28001003` | I found it by a well | Your one answer to his question |

- The hand-in takes goods `8181` now instead of the Exalted Flesh stand-in.
- The gift. The script awards a Glowstone, which can't be what "not from my usual stock, but something rather more special" was meant to be. **Invented**: item lot `100420` is now a Larval Tear.
- A map marker for him, shown once you've spoken to him there.

**Needs building.**

- The second letter, goods `8181`: "A letter written about the caravans. It seems to have been sent from the capital underground." His reaction puts it at a well. **Recovered** item, **inferred** location: the well in Leyndell that leads down to the Shunning-Grounds.
  **Built, but in the wrong place.** A carrier pigeon carries it, and killing it gives you the letter, the same way the crow on Gate Town Bridge does. The game has an unused "Carrier Pigeon (Leyndell)" row (`NpcParam` `60720134`) with the same something-on-its-leg look, which is what I used. It doesn't fly off: its event switches its AI off so you can actually reach it. Item lot `11000775`, event `11003727` in `m11_00_00_00`.

  The honest part: the bird is not by the well. I tried three times to work out the well's position from the map data and was wrong three times (a gap between two walls, an open area with no well, and the inside of a house). For now the bird stands in the open area east of the main avenue, at (-139.5, -44.5, -178.5), which is at least somewhere you can walk to. So "I found it by a well" doesn't yet match where you find it. Fixing it takes one thing: the coordinates of the well, read off a map viewer such as Smithbox, written into `src/map/m11_00_00_00/Part/Enemy/c6072_9000.xml`.
- The sign he leaves in Leyndell. The developers' "Seek the western edge of the main road" message shows at his spot once he's gone underground. I pass its flag (`11009315`) as the third argument of event `35003713`, which sets one flag after the move and has lost its arguments. **Inferred.**

### Shunning-Grounds: The Reunion (`4708`)

**Recovered.** The conversation in `x46` has two versions.

If you don't carry the Frenzied Flame, each time you talk to him you get the next of these: the buried-clan speech ("Did you see? What they did to my ancestors? The whole clan, buried alive."), then "we won't be trading any longer... I don't want anything to do with you Tarnished lot any more," then an apology for getting you into this, and from then on a short refusal.

If you already carry it: "Wait, what's that? That burn... You've inherited the flame of frenzy! Oh, that's it... That's what I need..."

There's no shop in this stage. That's the developers' choice, and it's the emotional turn of the quest, so it stays.

**How he leaves: recovered.** Event `35003714`, "in front of the Three Fingers, real-time transition," still has its logic. When you enter a particular area after hearing either the buried-clan speech or the flame reaction, it sets a request flag (`35009261`) and wakes event `4719`. The area itself is the lost argument.

**Built.**

- The move. Event `35003713` is started again with three arguments: a new request flag (`35009258`), the well conversation (`11009307`), and the Leyndell sign (`11009315`). Event `4719` reads the request and moves him from `4707` to `4708`.
- Where he sits. **Inferred.** His first line assumes you've both seen the buried merchants. Their bodies line the long shaft below the Cathedral of the Forsaken, so he sits at the bottom of it, a few steps from the Frenzied Flame Proscription grace. He is character `35000710`, the ID the developers reserved, with `NpcParam` `32000135`, another unused row for him, and the talk script `t800003500` they left in this map's bundle. I first tried a spot between two of the bodies and learned the hard way that they lie on ledges in the shaft: he fell.
- The developers' stub event `35003710` ("NPC initialization, reunion under the royal capital") only hid him. It now shows him while `4708` is on, following the Church of Elleh event.
- Worth knowing: that shaft is behind Morgott's seal, so in a normal game you can't reach him here until Morgott is beaten.

**Needs building.** The trigger area for the move to the Three Fingers.

### Shunning-Grounds: Praying (`4709`)

**Recovered.** He can't be spoken to. Within about ten meters he recites the prayer (conversation 800070), repeating roughly every 35 seconds: "O Three Fingers, throw wide the door. Please, bestow unto me the yellow flame of chaos."

The developers' name for this state is "in front of the Three Fingers," so he's at the door.

**How he leaves: invented.** Nothing survives. My proposal is the smallest thing that works: once you've been close enough to hear the prayer, he's in the next state after a reload. You hear him ask for the flame, and when you come back, he's had his answer.

One thing to check in testing: Hyetta ends her own quest at that same door.

### Shunning-Grounds: Dying (`4710`)

**Recovered.** The conversation in `x47`, again in two versions.

If you don't carry the flame: "The frenzied flame...burned me... I was not... a suitable home." He doesn't recognize you ("Unknown warrior...") and passes on the instructions for reaching the Three Fingers himself: "Divest yourself of everything, and head to the door."

If you do carry it, the script plays a stand-in line from the Church of Elleh. Conversation 800072 is unreferenced, opens the same way, and ends "Dear Lord, Lord of Chaos... Melt away the curses, suffering, and despair." He's speaking to you as the Lord of Frenzied Flame. That's the line that goes here. **Inferred.**

**How it ends: inferred from recovered code.** Both versions set flag `35009270` when he finishes speaking, and nothing reads it. Event `35003715`, "death execution," waits on a flag argument and then kills its character two seconds later. Those two halves fit together.

## The Whole Thing in One Table

| Move | Trigger | Label |
|---|---|---|
| Elleh to Liurnia | You hear the departure notice (800011), offered after the Great Caravan conversation and discovering Liurnia | Invented |
| Liurnia to Leyndell | You hear "I'll be packing up shop again," offered after discovering the Academy of Raya Lucaria. Sets `1037429263` | Gate recovered, link inferred |
| Leyndell to the reunion | You enter the Shunning-Grounds after the well conversation (`11009307`), through event `35003713` | Event recovered, arguments inferred |
| Reunion to praying | You enter the area by the Three Fingers after his speech, through event `35003714` | Recovered, apart from the area |
| Praying to dying | You've heard the prayer, then the world reloads | Invented |
| Liurnia or Leyndell straight to the reunion | The capital has burned | Invented |
| Dying to dead | He finishes speaking (`35009270`), through event `35003715` | Event recovered, arguments inferred |

Two inventions in the six moves of the normal path, plus one invented fallback for a burned capital. I can live with that.

## What Can Go Wrong

- **You attack or kill him.** His hostile and dead states (`4700` to `4703`) are shared across every stage, and the standard handlers for them are already running in Leyndell for a character that doesn't exist. Liurnia and the Shunning-Grounds need the same handlers started.
- **You never find a letter.** He stays where he is and keeps trading. Nothing breaks.
- **You take the Frenzied Flame early.** Covered by the developers: both Shunning-Grounds conversations have a version for it.
- **You burn the Erdtree while he's in Leyndell.** The capital he's standing in is replaced by a different map. If he's already told you about the well, the move to the Shunning-Grounds still works, because that trigger lives down there. If he hasn't, or if he's still in Liurnia, the Leyndell stage is skipped and he goes straight to the reunion. That player misses the second letter and the gift.
- **You're past all of this on an existing save.** A mid-game save still has him at Elleh with every topic available, so the quest starts normally. Worth testing, not worth designing around.

## What This Adds to the Game

A running list, so the scope is honest. No flag numbers yet. I still have to confirm which ranges the game saves before I allocate any.

| New thing | Why |
|---|---|
| A flag for "heard the Great Caravan conversation" | Orders the two new Elleh topics |
| A flag for "heard the departure notice" | The Elleh exit |
| A request flag for the reunion | First argument of event `35003713` |
| A flag for "heard the prayer" | The praying exit. The existing `35002710` resets on reload |
| Shop rows for Liurnia and Leyndell | So Kalé keeps his own stock |
| Two letters placed in the world | Goods `8156` and `8181`, with their names repaired |
| Three `TalkParam` rows | The voiced lines that have none |
| Eleven menu labels | Six blank, five missing |
| Five characters and two mules, at most | Liurnia, Leyndell, and the three Shunning-Grounds states |

Everything else is reconnecting what's already there.

## Decisions Still Open

The reasoning behind each settled item, including the options I turned down, is in [DECISIONS.md](DECISIONS.md).

1. **The Elleh exit.** Settled: opt-in, as proposed above. See [DECISIONS.md](DECISIONS.md).
2. **The praying exit.** Settled: a reload after you've heard the prayer, as proposed above.
3. **The gift.** Settled: a Larval Tear replaces the Glowstone.
4. **The burned capital.** Settled: once the capital has burned, the Leyndell stage is skipped and he goes straight to the reunion.
5. **Positions.** Where he stands in all three places, and where the two letters are. That's the next milestone, and it needs eyes on the game.
