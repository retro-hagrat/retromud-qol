# RetroMUD quality of life for Mudlet

Quality-of-life aliases and triggers for [RetroMUD](https://www.retromud.org).

Type `qol` in Mudlet to check that the package is installed. It prints the package version. Type `qol help` to
see a list of the commands that the package adds, with one line for each.

## Walks

`walk` walks you from a known place to another, one command per step.

    walk                       list the places you can walk from
    walk ngate                 where ngate leads: its walks, and the walks back from it
    walk ngate stat            only the places from ngate that contain "stat"
    walk ngate gydnia          walk from ngate to gydnia
    walk wsh sgate             walk back: the walk sgate wsh, reversed
    walk nin                   no place is called nin: list the places that contain it
    walk n;4 ne;2 n            walk a route you type (it must contain ; or ,)

There are about 1100 named walks from 58 places. Some places have other names (`sgate` is `sungate`, `ign` is `ignadv`, the Igneous Adventurer's Guild), some
destinations have nicknames (`statue6` is `gydnia`), and some places get every walk of a nearby place by
walking there first (`keystone` gets the walks of `ngate`). Like `wt`, a walk is blind: it only works from the
place it names, and a blocked step does not stop the rest.

If there is no walk from A to B but there is one from B to A, `walk A B` walks it backwards. Every step must
have a known opposite (`n` and `s`, `in` and `out`, `path` and `leave`, ...). If one does not, for example
`charthur`, the walk is refused and nothing is sent. Some named exits are reversed the way Froggy used them, and
may be wrong in other places: `leave` becomes `tower`, `deeper` becomes `w`, `alcove` becomes `out` and `bridge`
becomes `off`.

The Adventurer's Guild of each major city is `<city>adv` (`ignadv`, `edonadv`, `keystoneadv`, `sauradv`, `scaradv`,
`suthnasadv`). The old names (`ign`, `edon`, ...) still work. A walk back into a city from its gate tile ends with
the exit `gate` where the city has one. `eldoria` (the ferry landing on Eldoria) has walks to every area on the island map: `walk eldoria` lists them.
Each planet's main city has a shop run, started at its Adventurer's Guild: `walk edon edonsell`, `walk ign ignsell`,
`walk keystone keystonesell`, `walk saur saursell`, `walk scar scarsell` and `walk suthnas suthnassell`. It sells carried
items (`sell carried`) at the armor, weapon and general shops, deposits all at the bank, and walks back to the guild.
`walk abarack abasell` (`walk aba abasell`) does the same in Abarack on Welstar, from the tile outside the South Gate: the
luxury armours, luxury weapons, armoury, smithy and general store, then the bank, then back out to that tile.
`walk abarack abaluxarmor` and `walk abarack abaluxweapon` go to the luxury armours and the luxury weapons shop alone.

Lists are in columns no wider than 80 characters. Other names are folded into one line under each list, for
example `other names: sgate = sungate, statue6 = gydnia`. Every other name still works when you type it.

The walks are in `src/scripts/transport/walks.lua`.

## Protections

The package tracks your protections (buffs) and debuffs, and those of your party, from the game's messages.
It prints a line when one goes on, is about to fall, or ends, and colours the message that caused it. It tracks
about 180 protection spells.

    prot name <name>           tell it your character's name (do this once)
    prot pssa                  read your party from the game (any pssa you send also updates it)
    prot                       what is on you and your party, with the time left
    prot self | prot <name>    one person
    prot time <name> <seconds>|default|off   change how long a protection lasts
    prot warn <name> <seconds>|default|off   change when the warning comes
    prot reset [self|<name>]   forget protections, for example after you die
    prot unknown               messages it could not tell apart
    prot highlight on|off      colour the messages or not
    prot watch [<name> [<n>]]  show your watch list, or add to it, or move one to number n (see below)
    prot unwatch <name>        take one off that list

Times come from each spell's duration. When the game warns that a protection is near failing, the time is
corrected from the warning. Many spells last a time that depends on the caster's skill or stats. Those show
"(no timer)" and stay on until their end message comes. A party member's warnings go to whoever cast the spell,
so their times are often estimates.

Some messages are the same for many spells, for example `You protect yourself.`. The package tells them apart
from the chant, from the messages around them, or from a later warning. It only reads the game's output, never
what you type. About 30 spells have no chant and no message of their own, so they cannot be told apart from
other spells when they start; those are not tracked (for example the resist-element spells, the masks and
scarab). What it cannot tell apart is listed by `prot unknown`. Please report those lines. A message that names the whole party in one
line, such as protect party's "Ann, Bob and Cy glow purple for a moment.", counts for each person in it.

Your party list comes from `pssa`. Only people in it are tracked, so run `prot pssa` after the party changes.

### Watch list

The watch list is the protections you care about most, in your order. The retromud-gui party panel will show
the first 8 on each party member's row (planned). Without the GUI, the list is kept but changes nothing.

    prot watch stone skin      add Stone Skin at the end
    prot watch stone skin 1    move it to number 1, or add it there
    prot unwatch stone skin    take it off
    prot watch                 show the list with its numbers

The list is saved with your settings.

### For other packages

Other packages can read the protections with `rmqol.prots.get()`, `rmqol.prots.defs()`,
`rmqol.prots.watch()` and `rmqol.prots.me()` (the name set with `prot name`, or nil), and listen for the `rmqol.onProt`, `rmqol.onParty` and `rmqol.onProtWatch` events. Check
`rmqol.prots.contract` first. See `doc/prd/protections.md`, section 4.10.

## World transport

The world transport aliases walk you to a world exit. An alias is a short command that runs a script. These aliases send one plain command for each step. They do not use the map. For this reason, each walk works only from the room in the table below. If you start in another room, the walk ends in the wrong place.

The routes come from the [world exits page](https://retrowiki.wikidot.com/world-exits) of the RetroWIKI (page revision 2125, 18 July 2025). The routes are in `src/scripts/transport/routes.lua`. If the wiki changes, edit that file.

Type `wt` to list all aliases. In the alias editor of Mudlet, the aliases are in the group `retromud-qol` / `world-transport`. This group is separate from your own aliases, so the names never clash.

| Alias | Walks to | Start here |
|---|---|---|
| `wt shaft <0-9>` | a Crypt shaft | Ngate Igneous, the north gate of Igneous City on Crypt |
| `wt ship <name>` | a Wysoom ship | Sgate Sauronan, the south gate of Sauronan on Wysoom |
| `wt key <name>` | an exit near Keystone | Ngate Keystone, the north entrance to Keystone |
| `wt pod <name>` | a Sosel pod | Wgate Edon, the west gate of Edon on Sosel |
| `wt grove <name>` | the same Sosel pods | the secluded grove, the exit of the Druid guild to the jungle on Sosel |
| `wt gate <name>` | a Perdow gate | the Quest Shrine in the SW corner of Perdow |

These names work with the aliases:

- ship: `bar` Barrier Island, `esh` Eastern Shore, `lag` Lagoon, `nep` Northeast Point, `swa` Swamp, `toh` Tohunga Island, `tro` Tropical Island, `val` Valley of Dreams, `wcl` Western Cliffs, `wsh` Western Shore.
- key: `aba` Abarack, `alt` Altar/Forest, `bio` Biomancer, `gyd` Gydnia, `key` Keystone, `pal` Paladin, `tem` Templar.
- pod and grove: the world that you want to reach. The names are `welstar`, `perdow`, `wysoom`, `crypt`, and `raji`.
- gate: `crypt`, `perdow`, `raji`, `sosel`, `welstar`, `wysoom`, `castle`, `cave`, and `pocket`.

The walks send one command for each step. A blocked step (for example a door or a monster) does not stop the rest of the walk.

These exits have no alias:

- The exits of Raji. They move around inside the Rift.
- The daily list of which shaft, ship and statue lead where. It changes at each boot. See the wiki.
- The Welstar statues.
- The Crypt shafts A to G. The wiki has no walk for them.

## Feast countdown

When someone starts a feast the game says `<name>'s jaws widen and a bit of drool slobbers from them.` The feast
lands 3 combat rounds later. The package counts the rounds from the `*** NEW ROUND ***` lines and sends
`think Feast incoming (N rounds): <name>` at the warning and at each round. The countdown ends when the feast lands
or when the feaster dies. It does not know who the feast is aimed at, and an interrupted feast shows no line. The
trigger is in `src/scripts/feast/feast.lua`.

## Equipment lookup

`req` and `rmob` look up equipment on [retroeq.com](https://retroeq.com). `req` searches for items by name.
`rmob` searches for the items that a mob carries. You need Mudlet 4.10 or newer.
These commands are a rewrite of a script by Froggy. See Credits at the end of this file.

### Look up an item or a mob

1. Type `req` and part of an item name. For example, type `req modus`.
2. To look up more than one item, separate the names with commas. For example, type `req venom,malice`.
3. To look up a mob, type `rmob` and the mob name. For example, type `rmob baraticus`.
4. To look up more than one mob, separate the names with commas. For example, type `rmob signevda,basilisk`.

If you type `req` or `rmob` with no name, the package prints a short reminder of the command.

Each result is one line: the item name, the mob that carries it in brackets, and the item stats. The package
shows the first 50 results. If there are more, the package tells you how many it did not show. To get fewer
results, search for more words.

### Use the menu

Each result starts with `[ menu ]`. Click it to open the menu. These actions are in the menu:

- Copy the line to the clipboard.
- Say the line to your party with `party say`.
- Open the item on retroeq.com in your browser.
- Open all items of that mob on retroeq.com in your browser.

A left click runs the first action in the menu. The default first action is to copy the line. To change it,
use `reqset click` (see below). If a line has no item name or mob name, the menu does not show the actions that
need them.

### Change the settings

Type `reqset` with no words to see the settings. To change one, type `reqset`, the setting name, and a value.

    reqset player <name>|off        also show the equipment of this player (default: the name from prot name)
    reqset unavailable on|off       show items that are not available (default: off)
    reqset window on|off            show results in their own window, not in the main window (default: off)
    reqset click copy|say|item|mob  the action of a left click on [ menu ] (default: copy)
    reqset colors <name>...|default  the colors of the result lines, in turn (default: two colors of the package)

The `click` values mean: `copy` copies the line, `say` says it to your party, `item` opens the item in the
browser, and `mob` opens the mob in the browser.

To see the color names that you can use, type `lua showColors()`. If you give a name that Mudlet does not
know, the package refuses it and keeps the old colors.

A separate window has no menu. Each result there starts with one link, and the link runs the action that you
set with `reqset click`.

The package keeps these settings in the `retromud-qol-settings` folder of your Mudlet profile. This is the same
folder that holds the protections settings. An update of the package does not remove them.

## Install

1. Download `retromud-qol.mpackage` from the `dist` folder.
2. In Mudlet, open the Package Manager (`Alt+O`), click Install, and pick the file.

Uninstalling the package puts your profile back the way it was before you installed it, with one exception:
your protections settings, watch list, party list and `req` settings stay in the `retromud-qol-settings` folder of your Mudlet
profile, so that an update does not lose them. Delete that folder to remove them too.

## Credits

The named walks, their nicknames, the idea of building walks on top of other walks, and reverse walks come from
Froggy's movement scripts.

`req` and `rmob` are a rewrite of Froggy's "EQ lookup commands for Mudlet" (version 0.7). The idea, the commands
and the retroeq.com query come from that script.

## Build

You need Java and [Muddler](https://github.com/demonnic/muddler/releases). The `muddle` command must be on your PATH.

    ./build.sh        # builds, then copies the package to dist/
    sh test/run.sh    # unit tests, needs a lua binary on PATH and lrexlib-pcre2:
                      #   luarocks --local install lrexlib-pcre2
