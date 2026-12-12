# Spec: eq lookup

Status: built, 2026-12-12.
Component: `retromud-qol`, script `src/scripts/eq/eq.lua`, alias group `eq`.

## 1. Purpose

Players look up items and the mobs that carry them on retroeq.com. `req` and `rmob` do it without leaving the
client. Based on Froggy's "EQ lookup commands for Mudlet" (0.7), rewritten to the package rules.

## 2. Behaviour

- `req <item>[,<item>...]` and `rmob <mob>[,<mob>...]` fetch `query_eq_simple?fmt=txt` with `getHTTP`
  (Mudlet 4.10+; older versions get a message, there is no file fallback).
- Terms are percent-encoded; commas stay, the site reads them as separate terms.
- A row looks like `name (mob) - stats`. Each row gets a `[ menu ]`: copy, `party say`, open the item in the
  browser, open the mob's items in the browser. The last two need the row to have that shape.
- At most 50 rows are shown.
- `sysGetHttpDone` and `sysGetHttpError` fire for every package: only answers for our own URLs are used.

## 3. Rules kept

- No globals but `rmqol`; handlers go through `rmqol.on`, so uninstall kills them.
- Menu actions are Lua functions, never strings built from site data. Site text goes through `cecho` with `<`
  spaced out, so it cannot start a colour or style tag.
- It never reads what the player types: `req` and `rmob` are our own aliases.

## 4. Settings

`reqset` (not `eq`, which may be a game command) sets `player`, `unavailable`, `window`, `click` and `colors`.
They are saved in `retromud-qol-settings/eq_settings.lua` (the deliberate exception of AGENTS.md rule 1) and
checked when loaded: a bad value falls back to its default, and a colour must be a name in `color_table`.
With no `player`, the name from `prot name` is used. The separate window is `rmqol-eq`; uninstall closes it.
A user window has no right-click menu, so each row there gets one link that runs the `click` action.

## 5. Not carried over

The `downloadFile` fallback, and the item-id link (the text format has no ids).
