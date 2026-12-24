Nomad's Burden {{VERSION}}
A restoration of Merchant Kale's cut questline in Elden Ring.

Source, docs, and the full story of what's recovered and what's invented:
https://github.com/jeffnyman/nomads-burden


BEFORE YOU PLAY

- This was built from Elden Ring executable version {{GAME_VERSION}}. If
  your game is a different version, don't use this download. Build the mod
  from source instead, which works against whatever version you have.

- Play offline, and never take a save that has run the mod online. me3
  keeps the game offline for you. Which save file to use is your choice:
  see YOUR SAVE below.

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

That's also how you start it every time after. Nothing is copied into your
game folder. To stop using the mod, start the game the normal way.


YOUR SAVE

You don't have to point the mod at any particular save. The last part of
that command, --savefile NomadsBurden.sl2, is optional, and there are two
ways to play.

A save of its own (what the command above does). The game uses a save file
called NomadsBurden.sl2, separate from your real one. The first time, that
file doesn't exist, so the game starts you with no characters and default
settings. To bring your characters and settings along, copy your real save
and rename the copy: saves live in %APPDATA%\EldenRing\<a long number>\.
Copy ER0000.sl2, and name the copy NomadsBurden.sl2. Your original is never
touched. This is the safe way, and the one I'd pick.

Your normal save. Leave the last part off:

   me3 launch --game eldenring --profile nomads-burden.me3

The game opens on your usual save, with your characters and settings. Start
a new character or carry on with one you have. If you do this:

- Back up ER0000.sl2 first.
- Only the characters you play with the mod are affected. Quest progress is
  kept per character.
- Once Kale has left the Church of Elleh for a character, always start that
  character through me3. In the unmodded game he'd be gone for it.
- Keep that character offline, in the unmodded game too.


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
