# Spec: speedwalk

Status: draft, 2026-12-10.
Component: `retromud-qol`, alias group `speedwalk` (and any other group that walks a route, such as
`world-transport`).

## 1. Purpose

Players walk the same routes again and again, for example from Igneous city's north gate down to the crypt
shafts. A walk that starts in the wrong room sends the player somewhere unexpected. This spec describes one
shared walk function that every route alias uses. It can optionally check the start room first.

## 2. Terms

- Route: a list of steps, written the way the [world exits wiki page](https://retrowiki.wikidot.com/world-exits)
  writes them: steps separated by `;`, with a repeat written as `2 n` or `#11 w`. A step that is not a
  direction (`gate`, `altar`, `church`) is sent as it is.
- Start room: the room a route must begin in, given by its room name (the title line the game shows).
- Start check: sending `look` and checking that the start room's name appears in the output.

## 3. What exists already

World transport (moved here from `retromud-gui`, 2026-12-10):

- `src/scripts/transport/routes.lua` (`rmqol.transport`) holds the wiki's routes, grouped by start room
  (`shaft`, `ship`, `key`, `pod`, `grove`, `gate`). `rmqol.transport.go(kind, name)` sends the steps, with no
  start check. Aliases: `wt` (help) and `wt shaft|ship|key|pod|grove|gate <name>`.
- `rmqol.transport.expand` reads a route into steps. A step is a direction or command with an optional count
  (`13 w`, `#11 w`, `9ne`, `6 hack overgrowth`); commands may have several words (`search wall`). Steps are
  separated by `;` or `,`, and empty steps (`;;`) are skipped. A route is capped at 400 steps.
- The command word is `wt`. `go` cannot be used: it is a game command.

Named walks (built 2026-12-10, from Froggy's movement scripts, credited in the README):

- `src/scripts/transport/walks.lua` (`rmqol.walks`) holds the data: `W.routes` (origin → destination →
  route), `W.nicknames` (other names for a destination from one origin), `W.originAliases` (other names for
  an origin) and `W.chains` (`{ to, from }`: every walk from `from` also starts at `to`, by walking to `from`
  first; an existing walk is replaced only by one with fewer steps). `W.build()` applies them in that order.
- The `walk` alias, in the `speedwalk` group: `walk` lists origins, `walk <origin>` lists destinations,
  `walk <origin> <dest>` walks, and `walk <route>` walks a typed route (it must contain `;` or `,`). No start
  check yet.
- Reverse walks (built 2026-12-10, from Froggy): `walk A B` with no walk from A to B, but one from B to A,
  walks the B → A walk backwards. A direct walk always wins. Each step is mapped through `W.opposite`
  (Froggy's table of opposites, including named exits such as `path` → `leave`). A step with no opposite
  refuses the whole walk, naming the step. This adds 591 walks.
- Listings (built 2026-12-10): `walk` lists origins, and `walk <place>` works for any origin or destination.
  It lists the place's direct walks and, separately, the places it can walk back to by a reversed walk.
  `walk <place> <text>` with no such walk lists only names containing `<text>`. An unknown place lists the
  places whose names contain it. Names are in columns read downwards, as many as fit in 80 characters (5 for
  the longest names, 13 characters). Nicknames and origin aliases that lead to the same walk as their main
  name are folded into an `other names:` line under the list. Output is tagged `[walk]`.
- The import fixed three problems in the source: a lost duplicate `grove` table, `say join|bribe <guild>`
  placeholder steps, and an upper-case `10 S;5 W`.

The requirements below add the shared walk function and the start check on top of this.

## 4. Requirements

### Walk function

1. Every walk (`walk`, `wt`, and any later alias) sends its steps through one function,
   `rmqol.walk(route, opts)`. No alias sends steps itself.
2. `opts.start` is optional. If it is missing, the walk runs straight away and no check is done.
3. The function reads routes with `rmqol.transport.expand`.
4. Start rooms are given per origin, in one table: `W.starts[origin] = "<exact room title>"`. A named walk
   passes its origin's start room. Origin aliases share their origin's start room. `wt` groups get start rooms
   the same way, by group.

### `walk` alias

5. The `walk` alias behaves as described in section 3. A typed route has no origin, so it is never checked.
6. `walk` with nothing after it prints a usage line and the list of origins, and sends nothing.

### Start check

7. The start check must not need `retromud-mapper`. It works the same whether or not the mapper is installed.
8. Check: send `look`, collect the lines until the next prompt (`isPrompt()`), and pass if any line, with
   trailing spaces removed, is exactly the start room name. The check does not try to work out which line is
   the room title.
9. If no prompt arrives within a timeout (a few seconds), the result is "unknown" and is handled the same way
   as a mismatch.
10. The temporary trigger and timer used by the check are killed as soon as the check ends. They are
   registered through `rmqol` so that uninstalling the package removes them, as `AGENTS.md` requires.

### Setting

11. One setting, `startCheck`, controls the check:

   | Value | Behaviour |
   |---|---|
   | `off` | No `look`; every walk runs straight away |
   | `warn` | `look`; on a mismatch or unknown result, print a warning and walk anyway |
   | `stop` | `look`; on a mismatch or unknown result, print a warning and do not walk |

12. A walk without `opts.start` always runs, whatever the setting.
13. The warning names the expected room, for example `not at "<start room>"`.

## 5. Out of scope (first version)

- Waiting for each step to arrive before sending the next one. The mapper's speedwalk does this for map-based
  walks.
- Raji rift exits, which move around and have no fixed route.

## 6. Open questions

1. Default value of `startCheck`: `warn` (never refuse to walk) or `stop`? The user has said they don't want
   walks refused, which points to `warn`.
2. The exact room titles for the origins (`ngate`, `sgate`, `wedon`, ...) and for the `wt` groups. Froggy's
   `ngate` is the north gate of Keystone (its walks match the wiki's "Ngate Keystone" statue routes), not of
   Igneous.
3. The timeout length for the `look` check.
4. Is `look` output always the room title on a line of its own? The mapper's capture spec
   (`retromud-mudlet-mapper/docs/output-format.md`) supports this, but it has not been checked in game.
5. Longer names for `wt`, for example `wt statue gyndia` as well as `wt key gyd`? `walk` already has
   nicknames, so `wt` could become a set of `walk` origins instead.
6. Froggy's data is preferred over the wiki. Comparing where each route ends up shows that both use the same
   start rooms: 26 of the 30 routes in both sources end at the same place. Ships `bar`, `nep` and `tro`
   take other paths to the same place, and the wiki's Quest Shrine "routes" are coordinates that Froggy walks
   diagonally. Still to confirm in game: `ngate bio` (`14 s;2 w;bio`, wiki `13s,3w,u`) and `wedon crypt`
   (`8 e;mote`, wiki `9e`). `grove crypt` uses the wiki's `3 nw;8 w`, because Froggy's `3 n;8 w` was in the
   overwritten table and never ran. `aba` is not a conflict: the wiki's walk goes on to `adv`.
7. Do the wiki routes (last edited July 2025) still work?

Resolved:

- `walk` is safe to use as an alias name: Froggy's scripts already use it.
