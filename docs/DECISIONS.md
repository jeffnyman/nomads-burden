# Design Decisions

The [quest design](QUEST_DESIGN.md) left a handful of questions open, all of them in places where nothing of the developers' intent survives and I have to choose. This is the record of those choices: what the options were, what each would have meant, and which one I went with and why.

I'm keeping the rejected options on purpose. If a choice turns out to be wrong once it's playable, I want to know what the alternatives were without having to work them out again.

## 1. What Makes Kalé Leave the Church of Elleh

**The problem.** The trigger for his first move is gone. Whatever I pick is invented.

**What the evidence does say.**

- He announces it. The unreferenced conversation 800011 has him say "I'm thinking of moving elsewhere for a time."
- He was meant to leave even for players who barely knew him. In Liurnia he has two greetings: "I knew leaving the sign would be worth the trouble" if you'd shopped with him three times, and "We meet again, I see. It's me, Kalé" if you hadn't.
- The developers gated his other departure on exploration. Leaving Liurnia requires having discovered the Academy of Raya Lucaria on the map. It doesn't require beating anything.

**The options.**

| Option | The rule | What it gains | What it costs |
|---|---|---|---|
| A. Opt-in | He leaves only after you've heard the three "About Kalé" topics, the Great Caravan conversation, and the departure notice, and you've discovered Liurnia | Players who ignore him see no change from the shipped game | The "It's me, Kalé" greeting almost never plays, since anyone who heard that much has usually shopped with him too |
| B. Progress only | He leaves once you've discovered Liurnia, whether or not you ever talked to him | Fits the two-greeting evidence best, and both greetings get used | He vanishes from the first church in the game for players who never asked, taking the Crafting Kit and the Blaidd introduction with him |
| C. Hybrid | He leaves on discovering Liurnia, but only if you've spoken to him at least once. The departure notice plays if you happen to visit before he goes | Both greetings stay reachable | The same loss as B for anyone who greeted him once, and the notice becomes easy to miss |

**The choice: A.**

B is probably closer to what the developers built, and I'd rather say that plainly than pretend otherwise. But this mod has a rule that Kalé's shop and the Blaidd introduction at Elleh keep working. B and C break that rule for players who never opted into the quest, and for any other mod that assumes he's standing there. A keeps the restoration invisible until you engage with it.

The cost is one greeting that will rarely be heard. I'm leaving it wired up anyway, exactly as the developers had it, so it still plays for the rare player who qualifies.

## 2. What Moves Kalé from Praying to Dying

**The problem.** He's at the Three Fingers' door, reciting his prayer, and can't be spoken to. The next state has him burned and dying. Nothing survives of what connects the two.

**What the evidence does say.**

- The dying scene exists in two versions. If you don't carry the Frenzied Flame, he doesn't recognize you and passes on how to reach the Three Fingers: "Divest yourself of everything, and head to the door." If you do carry it, the unreferenced conversation 800072 addresses you as "Lord of Chaos."
- So he dies either way. A version recorded for a player who hasn't taken the flame means his death can't have depended on you taking it.
- The developers named the state "dies in the grip of the Three Fingers." He went through the door himself and was turned away.

**The options.**

| Option | The rule | What it gains | What it costs |
|---|---|---|---|
| A. Reload after the prayer | Once you've been close enough to hear him pray, he's dying the next time the area reloads | Both versions of the dying scene stay reachable. Works the same way as every other stage change | The moment itself happens off-screen |
| B. Tied to your choice | He dies only after you take the Frenzied Flame yourself | A direct line from your act to his fate | The no-flame version can never play. That's eleven voiced lines, including his instructions for reaching the door, made unreachable |
| C. Timed | He dies after a set amount of time, or a number of rests, following the prayer | Feels like time passing | Needs a counter that nothing in his scripts has a precedent for. Harder to test, and the moment is still off-screen |

**The choice: A.**

B is the tempting one. Your action leading to his fate is a satisfying shape for a story. But the developers recorded eleven lines for a player who arrives without the flame, and B guarantees nobody ever hears them. I can't square that with calling this a restoration. It is odd that they built it this way, and I don't have an explanation for it. I'd still rather keep everything they recorded reachable than tidy up their design.

C adds machinery and buys nothing over A.

One thing A does that's worth knowing: a player who hears the prayer, rests at the nearby site of grace, and walks back will find him dying a minute later. That's quick. It's also how each of his other moves behaves.

## 3. What the Gift Is

**The problem.** In Leyndell, after the second letter, Kalé says: "Take this, as a token of my appreciation. It's not from my usual stock, but something rather more special." The script then hands you a Glowstone, which he sells at the Church of Elleh. It's a placeholder, and it contradicts the line it follows.

**What the evidence does say.** Nothing about what the real item was. The only constraints come from the line: it isn't something he sells, and it's special.

One related fact, because it shapes the options. His bell bearing is attached to his character data, not to the Church of Elleh. As long as his later placements use the same character row, he still leaves it behind when he dies in the Shunning-Grounds. So the gift doesn't have to solve the problem of getting at his stock once he stops trading.

**The options.**

| Option | What you receive | What it gains | What it costs |
|---|---|---|---|
| A. Keep the Glowstone | The placeholder, as shipped | No invention at all | The line becomes a joke: he hands you something from his usual stock while telling you it isn't |
| B. An existing rare item with no combat impact | A Larval Tear | No new data and no balance change. Not something Kalé sells. A loose tie to his "I want to know who I am" speech | The thematic link is my reading. And it isn't unknown to his people: the abandoned merchant at Siofra River sells one |
| C. An existing rare item with real value | An Ancient Dragon Smithing Stone or a Golden Seed | Feels like a proper quest reward | Shifts balance. These are capped per playthrough, and one more is one more maxed weapon or flask upgrade |
| D. A new keepsake item | Something made for this mod, with its own name and description | Could be written to fit the story exactly | The most invention in the whole mod: new item data, new text, an icon, and lore I'd be writing in someone else's voice. Also the likeliest thing to collide with other mods |

**The choice: B, a Larval Tear.**

A keeps a contradiction the developers obviously meant to fix. D is where a restoration turns into fan fiction. Between B and C, B gives you something special without changing how strong a character can get.

This is the decision I'm least sure of. It's a taste call with no evidence behind it. If a better existing item turns up, swapping it is a one-line change.

## 4. What Happens to Kalé If the Capital Burns

**The problem.** Burning the Erdtree replaces Leyndell with a different map, the Ashen Capital. Kalé's Leyndell stage lives in the original, so it stops existing. Two kinds of player get caught:

- He's in Leyndell and hasn't told you about the well yet. His move to the Shunning-Grounds depends on that conversation, so he's stranded in a map that's gone.
- He's still in Liurnia. When he later packs up shop, he moves to a Leyndell that's no longer there.

A player who already heard the well conversation is fine. That trigger lives in the Shunning-Grounds.

**What the evidence does say.** Nothing about what the developers intended here. One line helps a little: in Leyndell he says he's "perplexed as to the path to take down there" and will "start looking into it." He was searching on his own.

**The options.**

| Option | The rule | What it gains | What it costs |
|---|---|---|---|
| A. Do nothing | A stranded Kalé is simply gone | No invention | The quest ends silently, and every Shunning-Grounds scene is unreachable for that player |
| B. Skip ahead | Once the capital has burned, the Leyndell stage is skipped. He goes straight to the reunion in the Shunning-Grounds, whether he was in Leyndell or still in Liurnia | Every Shunning-Grounds scene stays reachable | That player misses the second letter, the well conversation, and the gift. It also implies he found the way down alone |
| C. Place him in the Ashen Capital | A second Leyndell placement in the burned map, with the same conversations | Nothing gets skipped | A new placement in a map the developers never put him in, and "the shop is all set up" reads strangely in a ruin |

**The choice: B.**

A throws away the ending for a player who did nothing wrong. C invents the most and fits his dialogue the worst. B invents one rule and keeps the most recorded material reachable, which is the same reasoning that settled decision 2.

**Built.** The flag is `118`: the game's own "Erdtree in flames" event sets it at the moment it swaps Leyndell for the Ashen Capital. With it on, event `4719` sends a Kalé who is in Leyndell straight to the reunion, and a Kalé who packs up in Liurnia passes through the Leyndell stage and out of it in the same breath. A small event in the Shunning-Grounds (`35003718`) asks `4719` to look again whenever you arrive down there.

The Shunning-Grounds can still be entered on foot after the burn, so this works for a player who has never been down there. There's an open hole in the Ashen Capital, southwest of the Leyndell, Capital of Ash site of grace, toward the dragon's corpse. I dropped into it on a burned-capital save and the game announced the Subterranean Shunning-Grounds. What I didn't do is walk from there all the way to Kalé: the place is crawling with things that killed me first.

## 5. Where Kalé Stands in Liurnia, Given Patches

**The problem.** The one positional hint for Liurnia is a disabled merchant and mule left in Kalé's flag tile, at the Scenic Isle. I placed Kalé on those coordinates as a test and he appears there fine. But Patches stands three meters away during one stage of his own quest, and FromSoftware doesn't park two talking characters on top of each other.

**What the evidence does say.**

- Patches has two sets of "reunion at the lake" events. The older set is in the neighboring tile, `m60_38_41_00`. The set at the Scenic Isle is the one the developers labeled "new."
- The Liurnia merchant you can actually meet, with the same talk script and shop rows as the disabled one, lives in that neighboring tile.
- Put together: the merchant once had the Scenic Isle and Patches had the other tile, and they were swapped. When Patches arrived, the merchant was moved out. That's my reading, not something a script states.
- Patches is only at the isle while stage flag `3687` is on. That starts after you've met him in Murkwater Cave and then visited the lake, and ends when his quest moves on toward Mt. Gelmir or Volcano Manor. A player who never met him never sees him there. A player who never advances his quest never sees him leave.

**The options.**

| Option | The rule | What it gains | What it costs |
|---|---|---|---|
| A. Share the spot | Kalé stands on the leftover coordinates no matter what | Uses the one recovered position | Two talking characters three meters apart |
| B. Wait for Patches | Kalé only moves to Liurnia when Patches isn't at the isle | Keeps the recovered position, and keeps them apart | Quietly ties Kalé's quest to Patches'. Leave Patches parked there and Kalé never moves, with nothing to tell you why |
| C. A separate spot on the isle | Kalé gets his own position in the same tile, well clear of Patches, always | No dependency between the two quests. Still his flag tile | The exact position is mine, and needs scouting in the game |
| D. Two spots | The leftover position when Patches is absent, another when he's present | Uses the recovered position when it can | Two placements and extra logic for a small gain |

**The choice: C.**

B is the closest to what the developers appear to have wanted, which is to keep the two apart. But it makes one quest stall invisibly because of another, and I'd rather a player never have to wonder why Kalé won't leave the Church of Elleh. C keeps them apart without that trap.

The cost is that his exact position in Liurnia is my choice. The tile is still theirs.

**The position.** I put six candidate spots around the isle in a test build and walked them in the game. The one I picked is about ten meters south-southeast of the site of grace and roughly sixteen meters from where Patches stands: X -94, Z 16 in the tile's own coordinates, facing south. He's placed slightly above the ground there and settles onto it. The mule goes beside him.
