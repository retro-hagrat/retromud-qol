# Spec: protections

Status: built, 2026-12-10, version 1 (not yet tested in game) (second revision, after an adversarial review against the generated spell data and
the protection template source).
Component: `retromud-qol`, script group `protections`.

## 1. Purpose

Players keep protections (buffs) up on themselves and their party, and need to know when debuffs land and when
anything is about to fall. This spec describes a framework that tracks protections for the player and for
party members from game messages, with timers from each spell's known duration.

Long-term goal: the `retromud-gui` party panel shows each person's protections as icons. That is not part of
the first version, but the first version must make it possible without changes to this package (section 4.10).

## 2. Terms

- Protection: a buff or a debuff. Each has an id (`body_armor`) and a label (`Body Armor`).
- Definition: the data that describes one protection: id, label, kind, duration and message patterns.
- Who: whose protection it is: `self` for the player, or a party member's name.
- Record: the tracked state of one protection on one person, keyed by (who, id).
- Phase: what a message means:
  - `on`: applied.
  - `warn`: about to fall.
  - `off`: fell.
  - `active`: shows that the protection is on now, without saying when it started. Examples:
    `Bob is already protected by Body Armor`, or a line a spell repeats while it lasts.
- Hit: one pattern matching one game line: (protection id, phase, who).
- Candidates: the protections a line's hits name for one person.
- Unique line: a line whose hits name one candidate for each person. Ambiguous line: a line whose hits name
  more than one for the same person (for example `You protect yourself.`, which 98 spells send. For 60 of them
  it is the only line the player sees when the protection goes on).
- Deadline: a wall-clock time stored in a record (`warnAt`, `endsAt`). There are no Mudlet timers per record.

## 3. Scope

The first version includes:

1. Definitions generated from the spell source by `tools/spells`, plus a hand-written overrides file.
2. Tracking for the player and for the people in the party list.
3. Timers from each protection's duration, which the player can change, corrected by the game's warnings.
4. Resolving ambiguous lines from state, commands and other lines.
5. A manual reset.
6. Saving the state to a file so that it survives a Mudlet restart.
7. Text output, highlighting of matched lines, and a `prot` command.
8. An event and a query function for other packages.

The first version does not include:

1. Icons in the gui party panel.
2. Durations per caster or per caster level. Each protection has one duration (section 4.5). The game's
   warning corrects the end time when it arrives (requirement 20).
3. Tracking people outside the party list, such as monsters you debuff.
4. Any automatic reset on disconnect, death, quit or restart. Records do end on their own (4.4).
5. Definitions added by the player without editing the package.
6. Colour settings. Highlighting uses fixed colours and can only be turned on or off.
7. Protection against faked lines. Anyone in the room can `emote` a line that looks like a spell message. The
   party-list rule (31) limits the damage to the people the player tracks.

## 4. Requirements

### 4.1 Definitions

1. Definitions are data. Adding or fixing a protection needs no change to the engine.
2. A definition has these fields:

   | Field | Required | Meaning |
   |---|---|---|
   | `id` | yes | Unique, lowercase, no spaces. Used in commands and events. |
   | `label` | yes | Name shown to the player. The cast command uses it too (requirement 17). |
   | `kind` | yes | `buff` or `debuff`. |
   | `duration` | no | Seconds the protection lasts, from the spell source. |
   | `warn` | no | Seconds before the end when the game warns. For the protection template this is 20, and only when the duration is over 25. |
   | `chant` | no | The spell's chant (`set_spell_chant` in the source), as in `You chant '<chant>.'` (requirement 17). |
   | `self` | no | Patterns about the player: `{ on = {...}, warn = {...}, off = {...}, active = {...} }`. |
   | `party` | no | Patterns about someone else, same shape. |

3. At least one of `self` and `party` must be present. Any phase may be empty, because the game does not send
   every message to every person (4.4). Each phase is a list of Mudlet (PCRE) regex patterns.
4. Every `party` pattern must have a named capture `(?<who>...)` that holds the bare name. A `party` pattern
   without one is rejected. `who` is normalised before use (requirement 15).
5. A definition that breaks rules 2–4, or reuses an existing id, is rejected with one message naming the id
   and the problem. The other definitions still load.
6. Two files hold the definitions:
   - `src/scripts/protections/defs_generated.lua`: written by `tools/spells/export_defs.py`, never edited by
     hand. It holds only the fields in rule 2. It must not hold source paths, inherits, sample lines or
     classifier output (`AGENTS.md`, Public repository).
   - `src/scripts/protections/defs_overrides.lua`: written by hand, keyed by id. It is applied on top of the
     generated data when the package loads.
7. An override entry can have these fields. All are optional.

   | Field | Effect |
   |---|---|
   | `skip = true` | Do not load this protection. |
   | `label`, `kind`, `duration`, `warn` | Replace the generated value. |
   | `add = { self = {...}, party = {...} }` | Extra patterns, same shape as the definition. |
   | `drop = { "<pattern>", ... }` | Remove these generated patterns. |
   | `move = { ["<pattern>"] = "<phase>" }` | Give a generated pattern a different phase. Example: a line a spell repeats from `heart_beat` moves from `on` to `active`. |
   | `refresh = false` | An `on` hit for a record that is already `on` or `falling` changes nothing, instead of setting the deadlines again. |
   | `clears = "all"`, `"buff"`, `"debuff"` or `{ "<id>", ... }` | An `on` hit for this protection first turns those records of the same person `off` (cause `message`). For dispels and for spells that replace others. |
   | `maxAge = <seconds>` or `false` | Replaces the 3600 s limit for records without an end time (requirement 22). `false` means no limit. |
   | `handle = function(hit, ctx) ... end` | Last resort for a protection that no field above can describe. It gets each resolved hit for this protection and returns the hits to apply (none, the same one, or changed ones). |

   An override may also define a protection that the generator does not produce at all, with every field in
   rule 2. Each override that uses `add`, `move`, `clears` or `handle` has a transcript test (5.2).

### 4.2 Export rules (tools/spells, outside this repository)

8. `export_defs.py` exports a protection only when all of these hold:
   - Every exported pattern compiles, matches its own sample, and does not clash with another phase of the
     same spell (`check_patterns.py`).
   - Every exported pattern passes the checks in requirement 10.
   - The spell has no generator problem (for example a custom `do_spell_effect` that does not call
     `::do_spell_effect`), unless the overrides file has an entry for it.
   - It is in the protection family (`protection.json`), or it has a kept review in
     `tools/spells/out/reviewed/<id>.json` that passes `review_check.py`. Spells that only Kev labelled,
     and all debuffs, need review first.
9. Ambiguous patterns (`check_patterns.py` reports them as SHARED) are exported. The engine resolves them
   (4.3). The export prints how many there are.
10. The generator and `check_patterns.py` reject these messages and patterns:
    - A message sent only inside a `wizardp(...)` branch. Players never see it (example: `ac amount: ...`).
    - A pattern with fewer than 10 characters of fixed text outside its captures (example: `^\w+ causes`).
    - A pattern with two wildcards or captures next to each other (example: `^(.+?)(.+?)purple`).
    - A pattern that matches any line of the play corpus: logs of ordinary play (chat, combat, movement)
      kept in `tools/spells/corpus/`, outside this repository. The check is skipped, with a message, when
      the folder is empty.
11. Refusal lines that name a protection that is already on become `active` patterns. Examples:
    `<name> is already protected by <spell>` (protection template) and `You are already affected by a spell
    that increases your agility.`. Kev labels these `other` today. The generator must label them `active`.
12. `export_defs.py` also writes `tools/spells/out/samples.lua`: a transcript of every exported sample line
    with the hit it must give. It stays outside this repository (5.2).

### 4.3 Matching

13. One catch-all editor trigger (`src/triggers/retromud-qol/protections/`, pattern `^`) passes each game line
    to the engine. The trigger is an editor item, so Mudlet removes it on uninstall and a reinstall does not
    duplicate it (`AGENTS.md`). Its body only calls `rmqol.prots`. The command hook and the timer are
    registered with `rmqol.on` and `tempTimer`, and their IDs are kept so that uninstall kills them.
14. Performance: with every exported definition loaded, matching one line takes under 1 ms on average. The
    test suite checks this on a recorded line sample. To get there, each pattern is indexed by its longest
    run of fixed text, wherever it is in the pattern. A line is tested with the regex only when it contains
    that text (`string.find` with `plain`). A pattern with no fixed text is rejected by requirement 10.
15. The captured `who` is normalised:
    - A trailing `'s` is removed.
    - `you`, `yourself` and `your` (any case) become `self`.
    - The player's own name (requirement 35) becomes `self`. Example: the template's warning
      `Body Armor on <name> is near failing.` is a `party` pattern, but with the player's name it is about the
      player.
    - Any other name must be in the party list (4.7). Otherwise the hit is dropped.
16. Hits from `self` patterns have `who = self`.
    A `party` pattern may capture a list of names in `whos` instead of `who` ("Ann, Bob and Cy glow purple for
    a moment.", protect party). The list is split on commas and "and", `(*name*)` marks are dropped, and each
    name gives its own hit, normalised as in 15. When the line before is only names, commas and "and" and ends
    with a comma or "and", it is the first half of a list the game wrapped, and its names are added.
17. Ambiguity. If the hits for a line name more than one candidate for the same person, they are resolved in
    this order. The first rule that leaves one candidate wins.
    1. **State** (`warn`, `off` and `active` hits only): exactly one candidate has a record for this person
       that is not `off`.
    2. **Chant:** a chant line within 5 s before the line names exactly one candidate. The caster sees
       `You chant '<chant>.'` and everyone else in the room `<caster> chants '<chant>.'`; the game adds the
       full stop. A long chant wraps, so a line without the closing quote matches every chant that starts
       with its text, if it shows at least 10 characters. Anyone's chant counts, so this also resolves casts
       by party members. Chants are unique among the protection template spells.
    3. **Command:** the last cast command the player sent (Mudlet `sysDataSendRequest`) within 30 s before the
       line names one of the candidates, and has not yet settled an `on` line for this person. (Casting takes
       a few rounds of concentration, so the result comes seconds after the command; one cast puts one
       protection on each person, so a later `on` line about them is not from this cast.) A cast command is `cast <spell> [at <target>]` for a hermetic spell
       (game help) or `invoke <spell> [at <target>]` for a spiritual one (game help).
       Either verb counts for any candidate, so definitions need no field for the spell type. `<spell>` is the text before the last ` at `, or the
       whole rest of the command without one. It names a candidate when it equals the candidate's label,
       ignoring case and repeated spaces. `cast stop` and `invoke stop` are not casts. The target must agree with `who`: no
       target, `me`, `self` or the player's name means `self`, `party` means the player or anyone in the
       party list, and any other target must equal `who`, ignoring case.
    4. **Neighbour line:** a unique line for one of the candidates and the same person arrives within 2 s
       before or after it. The ambiguous hit is held for up to 2 s while waiting.
    5. **Later evidence** (`on` hits only): the hit stays pending. If a unique `warn`, `off` or `active` hit
       for one of its candidates and the same person arrives while it is pending, the pending hit is applied
       to that candidate first, as if it had arrived at its own time, and then the new hit is applied. A hit
       is pending until the longest duration of its candidates has passed, or for 15 minutes when none of
       them has a duration. A newer pending `on` hit for the same person and the same candidates replaces
       the older one. Pending hits are not saved (4.8).

    A hit that no rule resolves, and a pending hit whose time runs out, goes in a list of the last 50
    unresolved lines (`prot unknown`), so that players can report them and maintainers can add overrides.
    If one line has hits for different people, each person is resolved separately.
18. A line can have hits for more than one phase or person. All resolved hits are applied, in the order of
    their patterns.
19. Patterns are anchored at the start (`^`) and never at the end, so a line the server wraps after the
    pattern's text still matches. A line wrapped inside the pattern's text does not match. Section 6
    lists this as a check to make in game.

### 4.4 States

20. Each record has one state: `on`, `falling`, `overdue` or `off`. A record that does not exist is `off`.
    This set is closed for contract 1 (requirement 51).

    | From | Event | To |
    |---|---|---|
    | any | `on` hit | `on`, `since` and deadlines set again from the hit's time (but see `refresh`, 7) |
    | `off` | `active` hit | `on`, with no `since`, `warnAt` or `endsAt` |
    | `on`, `falling`, `overdue` | `active` hit | no change |
    | `off`, `on`, `falling`, `overdue` | `warn` hit | `falling`, with `warnAt` = now and `endsAt` = now + `warn` (no `endsAt` without a `warn` value) |
    | `on` | `warnAt` passes | `falling` |
    | `on`, `falling` | 3 s pass after `endsAt`, and an `off` message can be seen for this person | `overdue` |
    | `on`, `falling` | `endsAt` passes, and no `off` message can be seen for this person | `off` (cause `timer`) |
    | `overdue` | 60 s pass after `endsAt` | `off` (cause `timer`) |
    | `on`, `falling`, `overdue` | `off` hit | `off` (cause `message`) |
    | `on`, `falling`, `overdue` | another protection's `clears` (7) covers it | `off` (cause `message`) |
    | `on`, `falling` without `endsAt` | `maxAge` passes after the last hit for it (22) | `off` (cause `timer`) |
    | any | `prot reset` that covers the record | `off` (cause `reset`) |

    The `warn` rows mean that the game's warning corrects the end time. That covers durations the package
    cannot know, such as the caster's `protwish` (×1.2 in the template), and records that started while
    the player could not see the `on` line.
21. "Can be seen" means the definition has at least one `off` pattern for that kind of person (`self` or
    `party`). In the protection template, the `off` line goes only to the person the protection was on, and
    the warning goes only to the caster. So for a party member the timer is the only way the record ends, and
    the player gets a warning only for protections they cast.
22. A record without `endsAt` (no duration, or timer turned off, or started by an `active` hit) ends after
    `maxAge` seconds without a hit for it: 3600 by default, or the override's value (7). Without it, a debuff
    whose `off` line was missed would stay forever, also across restarts.
23. Party members get records on the first hit that names them. Names are stored as the game writes them.
24. `state.lua` works only from hits and the time it is given. The adapter keeps one Mudlet timer, set to the
    nearest deadline of all records and pending hits, and calls `tick(now)` when it fires. Each change sets
    the timer again.

### 4.5 Durations and warnings

25. A protection's duration is its `duration` field. `prot time <id> <seconds>` replaces it, `prot time <id>
    default` puts it back, and `prot time <id> off` turns the timer off.
26. The warning time is its `warn` field. `prot warn <id> <seconds>`, `default` and `off` work the same way.
27. Settings apply the same way to the player and to party members.
28. Settings are saved in `getMudletHomeDir() .. "/retromud-qol-settings"` and loaded on start. That folder
    survives uninstall, so an update keeps them (see `AGENTS.md`). A settings file in the package folder,
    from before 0.0.2, is still read. The party list is saved in the same folder (`prots_party.lua`); one in
    the saved state, from before 0.0.3, is still read. The saved records stay in the package folder.

### 4.6 Reset

29. `prot reset` sets every record to `off` and clears the pending hits. `prot reset self` resets only the
    player. `prot reset <name>` resets one party member.
30. Nothing else resets records. A disconnect, a death, a quit or a restart leaves them as they were, until
    their deadlines or `maxAge` pass (4.4).

### 4.7 Party list

31. Only the player and the people in the party list are tracked. Hits about anyone else change nothing,
    print nothing and are not highlighted.
32. QoL owns the party list. It reads every `pssa` block it sees, whoever sent the command (the player, the gui
    or `prot pssa`). A block is the rows between two lines of `=====`; each row starts `|<name> |` and the
    name is the text before the first `|` after it, trimmed. Names are compared ignoring case. The game's
    answer without a party, `You are not in a party.`, is an empty list.
33. Each block replaces the party list and raises `rmqol.onParty(names)`. The gui currently parses `pssa`
    itself. Moving it to this event is a gui task.
34. `prot pssa` sends `pssa` to the game. When the block arrives, one line lists the names. The `pssa`
    output is not hidden.
35. The player's name is set with `prot name <name>` and saved with the settings. Until it is set, hits that
    name the player by name are treated as a party member (or dropped if they are not in the list), and `prot`
    shows a one-line hint.
36. People who leave the party keep their records until those end on their own (4.4), but new hits about them
    are dropped.
37. The party list is saved with the records (4.8). With an empty list, `prot` prints a hint to run
    `prot pssa`.

### 4.8 Saving and loading state

38. Records are saved to a file in the package's folder at most once every 5 s while they change, and on
    `sysDisconnectionEvent` and `sysExitEvent`. Times are wall-clock times (`os.time()`). Pending hits
    (requirement 17) are not saved.
39. On start the records are loaded and `tick(now)` runs once, so a record whose deadline passed while
    Mudlet was closed moves on by the rules in 4.4.
40. A missing or unreadable file starts with no records, and a damaged file is reported once. A bad file must
    never stop the package from loading.

### 4.9 Output and commands

41. Each change of state prints one coloured line naming who, the label, the new state and, for `off`, the
    cause (`fell`, `expired` or `reset`).
42. `prot` prints a summary of every record that is not `off`, grouped by person:

    ```
    [prot] Protections (2 people)

      You
        Body Armor       on        4:12 left
        Steel Skin       falling   0:15 left
        Poisoned         debuff    (no timer)

      Bob
        Body Armor       overdue   0:20 over
    ```

    - People: the player first (as `You`), then party members in A–Z order. A person with nothing active is
      left out. With nothing active at all, it prints `no protections tracked`.
    - Within a person: buffs before debuffs, then the soonest to fall first, then by label.
    - Time: `m:ss left` while a deadline is ahead, `m:ss over` while `overdue`, `(no timer)` without one.
    - Colours: `on` green, `falling` yellow, `overdue` grey. Debuffs are red in every state.
    - A last line gives the number of pending hits, if there are any: `1 unresolved, see prot unknown`.
    - `prot self` and `prot <name>` print the same summary for one person. The subcommands (`time`, `warn`,
      `reset`, `name`, `pssa`, `unknown`, `highlight`, `help`) take priority, so a party member named like one
      of them is shown only by `prot`.
43. `prot unknown` lists the unresolved lines (requirement 17), newest last, with the candidates of each and
    whether it is still pending.
44. `prot help` lists the commands.
45. Highlighting happens while the trigger runs, because Mudlet can only recolour the current line then
    (`selectCurrentLine()`, `fg()`, `resetFormat()`). A line is recoloured when it has at least one hit left
    after the who rules (15) and all of those hits have the same phase and kind, whether or not they are
    resolved yet. Colours come from `src/scripts/core/colors.lua`: `on` and `active` `spring_green`, `warn`
    `orange`, `off` `tomato`, any phase of a debuff `hot_pink`. Other lines are not recoloured.
46. `prot highlight on|off` turns highlighting on or off. It is on by default and saved with the settings.
    Highlighting is never the only signal: requirement 41 still prints a line for every change.

### 4.10 For other packages

This is the contract the gui will use to show buffs and debuffs on the player and party panels. The first
version builds and tests it, but does not change the gui.

47. `rmqol.prots.contract` is a number, `1` in the first version. It goes up only when a change would break a
    caller.
48. Each change of state raises `rmqol.onProt(who, id, state, cause)`. `cause` is `message`, `timer` or
    `reset`. Each record a reset turns `off` raises its own event.
49. `rmqol.prots.get(who)` returns the records for one person as `{ [id] = record }`, and
    `rmqol.prots.get()` returns `{ [who] = { [id] = record } }`. Records that are `off` are left out.
50. `rmqol.prots.defs()` returns `{ [id] = { id, label, kind, duration } }` for every loaded definition.
51. A record has these fields:

    | Field | Meaning |
    |---|---|
    | `who` | `self` or the party member's name |
    | `id` | protection id |
    | `state` | `on`, `falling` or `overdue` |
    | `since` | wall-clock time (`os.time()`) the protection went on, or `nil` when it is not known (an `active` or `warn` hit started the record) |
    | `warnAt` | wall-clock time of the warning, or `nil` |
    | `endsAt` | wall-clock time the timer ends, or `nil` |

    Callers must ignore fields they do not know. A later contract may add states. A caller that sees a state
    it does not know treats it as `on`. A caller works out time left from `endsAt` itself. No event is raised
    every second.
52. `rmqol.onProtsReady` is raised once the definitions and saved records are loaded. A caller that starts
    first listens for it. A caller that starts later checks `rmqol and rmqol.prots` and reads `get()`.
53. `rmqol.onProtsGone` is raised when the package is uninstalled, before `rmqol` is removed.
54. Every value returned is a copy, so a caller cannot change the stored state.
55. The watch list is the player's choice of protections for a display such as the gui, in their order.
    `prot watch <name>` adds one at the end, `prot watch <name> <n>` puts it at number n (adding or moving
    it), `prot unwatch <name>` removes it and `prot watch` lists them with their numbers. A display may show
    only the first few (the gui shows 8), so the order is how the player chooses what is shown. It is
    saved with the settings (28) and empty until the player adds one. `rmqol.prots.watch()` returns the ids,
    and `rmqol.onProtWatch(ids)` is raised when it changes, and also after `prot name` sets the name (56),
    so a display redraws the player's row.
56. `rmqol.prots.me()` returns the player's name as set with `prot name` (35), or `nil` when it is not set
    or the package has not started. It was added to contract 1, so a caller checks that it exists before
    calling it.

## 5. Design

### 5.1 Modules

Only the adapter touches Mudlet. Every other module is plain Lua: it gets the time and the regex function as
arguments, so `test/run.sh` can run it without Mudlet.

| File (`src/scripts/protections/`) | Job |
|---|---|
| `defs.lua` | Merge generated data and overrides, validate (4.1), build the fixed-text index (14). |
| `match.lua` | `match(line)` → raw hits, with `who` normalised (15, 16). Regex only: no time, no state. |
| `resolve.lua` | `feed(hits, now, state)`, `sent(command, now)` and `tick(now)` → resolved hits. Holds the 2 s window, the pending hits and the unknown list (17). Reads state only through the query it is given. |
| `state.lua` | `apply(hit, now)`, `reset(who)`, `tick(now)` → list of changes. Records, deadlines, `clears` and `maxAge` (4.4). |
| `view.lua` | Text for `prot`, state lines and `prot unknown`. |
| `store.lua` | Records and settings to and from a string. No file access. |
| `mudlet.lua` | The adapter: the trigger, the command hook, the one timer, file io, `raiseEvent`, highlighting, the `prot` alias. |

`resolve.lua` sits between `match` and `state` so that the matcher stays a pure function of the line, and
the rules that need time, commands and state can be tested on their own.

### 5.2 Testing

1. Unit tests in `test/prots_*_test.lua`, in the style of `test/walk_test.lua`, one file per module. They need
   `lrexlib-pcre2` (`luarocks install lrexlib-pcre2`), which is the library Mudlet's `rex` is built on. If it is
   missing, `test/run.sh` stops with a message that says so.
2. Transcript tests: a list of `{ t, line }` or `{ t, sent = command }`, replayed through `match`, `resolve`,
   `state` and `tick`, with the expected changes. The lines are made up, in the shape of the game's lines.
   They cover:
   - every row of the table in 4.4;
   - each ambiguity rule in 17, including a `party` cast and a pending hit that runs out;
   - the `who` rules, and a line with a long name wrapped after the pattern's text (19);
   - restart (`store`, then `tick`), and party list changes;
   - every override that uses `add`, `move`, `clears` or `handle` (7).
3. Data tests on the real definitions: every definition loads, and the performance limit in requirement 14
   holds on a recorded line sample.
4. Sample tests: when `RMQOL_SAMPLES` names the `samples.lua` file from requirement 12, `test/run.sh` replays
   it and checks that every sample line gives its hit. Without it the test is skipped with a message. This
   checks the exported data against the real messages without putting them in this repository.
5. Pattern tests against the spell source and the play corpus stay in `tools/spells` (`check_patterns.py`,
   requirement 10), because the samples come from MUD source and must not enter this repository.
6. In-game tests: the trigger wand scripts from `make_scripts.py` (`tplay <spell id>`).
7. Uninstall cycle as in `AGENTS.md`: after uninstall, no trigger, timer or event handler from this feature
   is left.

### 5.3 Spells that do not fit

Each kind of irregular spell has one rule, so that no spell needs engine code. Where a rule cannot decide,
the engine keeps less certain information rather than dropping the line.

| Irregular spell | Example | Rule |
|---|---|---|
| A line many spells share | `You protect yourself.` | Resolved by state, command, neighbour line or later evidence. Otherwise listed by `prot unknown` (17). |
| A message the player cannot see | party `off`, a warning about a spell someone else cast | The timer ends the record (20, 21). |
| A missed `on` line | Mudlet started after the cast | A `warn` or `active` hit starts the record (20). |
| A duration that depends on the caster | `protwish` gives ×1.2 | The game's warning corrects `endsAt` (20). `prot time` for the rest (25). |
| A missed `off` line, no duration | a debuff that ends quietly | `maxAge` ends the record (22). |
| A refusal that names the protection | `Bob is already protected by Body Armor` | `active` pattern (11). |
| A dispel, or a spell that replaces others | `The imprisonment dispels.` | `clears` in the overrides file (7). |
| A repeating or delayed line | `heart_beat`, `call_out` | `move` to `active`, or `drop` (7). |
| Wizard-only output, or a pattern with little fixed text | `ac amount: ...`, `^\w+ causes` | Rejected by the generator (10). |
| The player named in the third person | `Body Armor on <name> is near failing.` | `who` becomes `self` (15). |
| A pattern without a name | `^\w+'s heart dissipates\.` | Rejected for `party` (4). The generator now captures the shadow owner. |
| A custom `do_spell_effect`, or a name that is not plain text | 0 spells now: all 9 custom ones call `::do_spell_effect`, so the template messages hold | Exported. One that does not call it waits for an overrides entry (8). |
| A Kev label that may be wrong | 113 buffs reviewed against their source and exported; debuffs and buffs without an off line not yet | Not exported until reviewed (8). Most reviewed buffs have no fixed duration, so they show no timer. |
| Anything else | | `handle` in the overrides file, with a transcript test (7). |

## 6. Open questions

1. Can the player's name be learned from a game line without a command (for example a login line or the
   prompt)? If so, `prot name` becomes a fallback.
2. Which reviewed debuffs go in the first version?
3. To check in game: does the server wrap long lines (the template sends with `message("wrap", ...)`), and
   can the player turn wrapping off? Requirement 19 handles a wrap after the pattern's text only.
4. To check in game: does every message start on its own line in Mudlet, or can a prompt without GA come
   before it on the same line? The trigger patterns are anchored at the start of the line.

Resolved:

- `prot` is not a game command, so the package can use it.
- There are two types of spell: hermetic spells use `cast <spell> [at <target>]` and spiritual spells use
  `invoke <spell> [at <target>]`. `cast stop` and `invoke stop` stop the current action (game help).
  The spell must be given by its full name: short names do not work, so the command rule (17.3) compares the
  whole name with the label. The protection
  template already branches on this (`casttype == HERMETIC`).
- Names in protection messages match `pssa` names. Possessive `'s` is handled in requirement 15.
- One line can mean `off` for one protection and `on` for another: all resolved hits are applied (18).
- The first protections come from the generated data: the 98 spells of the protection template, with patterns
  that `check_patterns.py` passes.
- QoL owns the party list (32, 33).
- In the protection template, the `off` line goes only to the person the protection was on, and the warning
  goes only to the caster, and only when both are interactive (21).
- The template does not stack a protection: a second cast on the same person is refused with
  `<name> is already protected by <spell>` (11).
