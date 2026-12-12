# retromud-qol

A Mudlet package of player quality-of-life aliases (speedwalks and similar) and triggers.
The folder is `retromud-mudlet-qol`; the built package is `retromud-qol.mpackage`, the same pattern as
`retromud-mudlet-gui` (builds `retromud-gui`) and `retromud-mudlet-mapper` (builds `retromud-mapper`).

## Layout and build

- Built with Muddler, the same way as `retromud-mudlet-gui`. Package name and version are in `mfile`.
- `src/scripts/` holds Lua scripts, `src/aliases/retromud-qol/` holds aliases and `src/triggers/retromud-qol/`
  holds triggers. Each folder has a `*.json` that lists its items. An item's code is in `<name>.lua` next to it.
- Group items by topic in subfolders. To add a group, list it in the parent's json as
  `{ "name": "<group>", "isFolder": "yes", "isActive": "yes" }` and create `<group>/aliases.json` (or
  `triggers.json`) next to it. Alias groups so far: `speedwalk`, `guilds`, `world-transport`,
  `protections`, `eq`. Trigger groups: `protections`.
- `src/scripts/core/lifecycle.lua` owns the `rmqol` global. Register every event handler with `rmqol.on` so
  that uninstall kills it.
- Walk data is in `src/scripts/transport/walks.lua` (named walks, from Froggy, credited in `README.md`) and
  `src/scripts/transport/routes.lua` (`wt` routes, from the wiki). Keep the credit when you change the data.
- Output colours come from `src/scripts/core/colors.lua` (the "night sky" scheme). Print with
  `rmqol.say(tag, text, level)` and colour parts with `rmqol.c(role, text)`. Never write a colour name in other
  code. `cecho` has no escape for `<`: text in angle brackets that is not a colour name prints as it is, so do
  not double it. But `cecho` reads `<b>`, `<i>`, `<u>`, `<s>` and `<o>` (and `</b>` and so on) as bold, italic,
  underline, strikethrough and overline: never print those in text. Write `<seconds>`, not `<s>`.
- `@VERSION@` in a source file is replaced with the `mfile` version at build time.
- `./build.sh` builds `dist/retromud-qol.mpackage`. `sh test/run.sh` runs the unit tests (`test/*_test.lua`,
  plain Lua with fake Mudlet functions). The protections tests need `lrexlib-pcre2`, the regex library of
  Mudlet's `rex`: `luarocks --local install lrexlib-pcre2`.
- Muddler does not read an item whose name has a space: name triggers and aliases without spaces.
- Mudlet runs Lua 5.1: no `//`, no `goto`, and `load` does not take a string with an environment.
- To release: raise `version` in `mfile`, run `./build.sh` and commit `dist/retromud-qol.mpackage`.

## Public repository

This repository will be public. It must never contain MUD source code, copies of it, or data extracted from it
(spell files, bundles, Kev output). The spell analysis tools and their output live outside it, in
`~/projects/retro-hagrat/tools/spells`. Only finished, reviewed patterns that a player could see in the game
belong here.

## Specs

Feature specs are in `doc/prd/`, listed in `doc/prd/README.md`. Read the spec before you build a feature.
Build only specs with status `agreed`. When a spec is built, set its status to `built`.

## Rules

### 1. Namespacing

- Use one global table: `rmqol`. Create it with `rmqol = rmqol or {}`. Everything else is `local`. Never write
  other globals or touch `_G` directly.
- Prefix every name that can collide with `rmqol` / `retromud_qol`: named event handlers, Geyser elements
  (Mudlet reuses an element with the same name), editor items and folders.
- Events this package raises are named `rmqol.on<Something>`, the same as the mapper's `rmap.on*` events.
- Files go in `getMudletHomeDir() .. "/retromud-qol"`. Mudlet deletes that folder on uninstall. Settings that
  must survive a reinstall need a different folder, and that choice must be deliberate and documented here.
- Deliberate exception: player settings go in `getMudletHomeDir() .. "/retromud-qol-settings"`, because a
  package update is an uninstall and would lose them. Uninstall leaves this folder, and `README.md` tells
  players how to remove it. So far it holds `prots_settings.lua`, `prots_party.lua` and `eq_settings.lua`.

### 2. Working with the other retromud packages

- The other packages are `retromud-mapper` (global `rmap`), `retromud-gui` (global `rmgui`) and
  `retromud-bootstrap`. Sources are in the sibling folders of this one.
- Talk to them through events, not by calling into their tables. The mapper raises `rmap.onRoom`,
  `rmap.onMoved`, `rmap.onMoveFail`, `rmap.onSegment`, `rmap.onState`, `rmap.onMapping` and
  `rmap.onUiReady`. Read `retromud-mudlet-mapper/src/` for their arguments before you use them.
- Treat other packages as optional. Check `getPackageInfo("retromud-mapper", "version")` first, and keep
  working if it is not installed. Only list a package under "Required packages" if this one cannot work at
  all without it.
- The mapper already does speedwalking (`retromud-mudlet-mapper/src/60_speedwalk.lua`). Do not add an alias
  that duplicates or shadows one of its aliases. Use the mapper's speedwalk, or cover different ground.

### 3. Clean uninstall and reinstall

After uninstall, the profile must be exactly as it was before install. Reinstalling must not create
duplicates.

On `uninstallPackage`, Mudlet (see `Mudlet/src/Host.cpp`, `Host::uninstallPackage`) does this:

1. Raises `sysUninstall` and then `sysUninstallPackage`, with the package name as the argument. The package
   is still installed at this point, so its own handlers run.
2. Removes the package's editor items (triggers, aliases, timers, scripts, keys, buttons) whose top-level
   folder carries the package name, plus its fonts, its package info and `getMudletHomeDir()/<package>`.

Mudlet does **not** remove the following, so the `sysUninstallPackage` handler must:

- the `rmqol` global (`rmqol = nil` as the last step)
- `registerAnonymousEventHandler` handlers and named event handlers
- `tempTrigger`, `tempRegexTrigger`, `tempTimer` and `tempAlias` items (temp items carry no package name)
- Geyser windows and labels (hide them and remove them)
- any profile or UI setting changed by this package (borders, map colours, command-line style, and so on).
  Read the old value before changing it, and put it back.
- files written anywhere outside `getMudletHomeDir()/retromud-qol`, except the settings folder (rule 1)

How to do it:

- Prefer editor items (aliases and triggers in the package XML) to `temp*` items. Mudlet removes editor
  items on uninstall.
- Save the ID of every handler and temp item you create. Kill all of the saved IDs before you register any
  again, so that a reload or a reinstall never stacks duplicates.
- `sysInstallPackage`, `sysInstall` and `sysUninstallPackage` fire for every package. Check that the
  package name argument is `retromud-qol` before you act.
- Start on `sysLoadEvent` and on `sysInstallPackage` for this package. Stop on `sysUninstallPackage` for this
  package.
- Copy the pattern in `retromud-mudlet-gui/src/scripts/core/lifecycle.lua`. It saves handler IDs, stops
  modules in reverse order, kills its handlers, and then clears its global.
- Aliases call functions in `rmqol`. Keep logic out of the alias body.
- Never read what the player types: no `sysDataSendRequest` handler, and no alias that catches game commands
  such as `cast` to see them. Mudlet's package repository flags `sysDataSendRequest` for manual review, and our
  first submission with one was closed (2026-12-11). Work from the game's output instead.

### Testing uninstall

Every change that adds a handler, temp item, UI element, file or setting must be tested with this cycle:
install, uninstall, then check that `rmqol` is `nil`, that no handlers remain, and that any changed settings
are back to their old values. Then install twice in a row and check that nothing fires twice.

## Sources

- https://wiki.mudlet.org/w/Manual:Best_Practices
- https://wiki.mudlet.org/w/Manual:Mudlet_Packages
- https://wiki.mudlet.org/w/Manual:Event_Engine
- https://wiki.mudlet.org/w/Manual:Miscellaneous_Functions
- Mudlet source: `Mudlet/src/Host.cpp` (`Host::uninstallPackage`) and `Mudlet/src/TriggerUnit.cpp`
  (`TriggerUnit::uninstall`)
