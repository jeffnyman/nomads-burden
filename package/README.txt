Nomad's Burden {{VERSION}}
A restoration of Merchant Kale's cut questline in Elden Ring.

Source, docs, and the full story of what's recovered and what's invented:
https://github.com/jeffnyman/nomads-burden


BEFORE YOU PLAY

- This was built from Elden Ring executable version {{GAME_VERSION}}. If
  your game is a different version, don't use this download. Build the mod
  from source instead, which works against whatever version you have.

- Play offline, on a save file of its own, and never take that save online.
  The command under INSTALLING does both for you.

- Don't remove the mod partway through the quest. Once Kale has left the
  Church of Elleh, the unmodded game has nowhere to put him, so on that save
  he and his shop would simply be gone.

- It replaces regulation.bin and the game's common event script, which most
  large mods replace too. It won't sit alongside them without a merge.

- English only for now.


INSTALLING

1. Install me3, the mod loader: https://me3.help
   Use its installer, so that "me3" works from a command prompt.

2. Unzip this folder anywhere you like. Keep its contents together.

3. Open the unzipped folder in File Explorer, click the address bar, type
   cmd and press Enter. A command prompt opens in that folder.

4. Paste this line and press Enter:

   me3 launch --game eldenring --profile nomads-burden.me3 --savefile NomadsBurden.sl2

That's also how you start it every time after. Nothing is copied into your game folder. To stop using the mod, start the
game the normal way.


YOUR SAVE

That command uses a save file called NomadsBurden.sl2, separate from your
real one. The first time, that file doesn't exist, so the game starts you
with no characters.

To bring a character along, copy your real save and rename the copy. Saves
live in %APPDATA%\EldenRing\<a long number>\. Copy ER0000.sl2, and name the
copy NomadsBurden.sl2. Your original is never touched.


FINDING THE QUEST

Talk to Kale at the Church of Elleh and ask about him. He has more to say
each time you rest and come back, and once you've found a site of grace in
Liurnia, he'll tell you he's moving on. After that, follow the signs he
leaves behind.

The last part of the quest is under the capital, behind the altar in the
Cathedral of the Forsaken. The game keeps that way sealed until you've
beaten Morgott.


WHAT'S IN HERE

mod\                    The mod's files, loaded by me3.
nomads-burden.me3       The me3 profile that points at them.
LICENSE.txt             MIT, for my own work. Elden Ring belongs to
                        FromSoftware and Bandai Namco.
CHANGELOG.txt           What changed in each version.
