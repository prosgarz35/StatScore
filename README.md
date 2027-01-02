# StatScore

Lightweight, single-file item stat scorer and upgrade comparator for **World of Warcraft 3.3.5a (`30300`)**.

> Currently supports **Holy Priest** only (active automatically on `PRIEST` characters). Additional classes and specs can be added later via stat weight tables.

## Features

- **Tooltip stat score**: adds `StatScore (Holy): <score>` to `GameTooltip`, `ItemRefTooltip` (chat item links), and comparison tooltips (`ShoppingTooltip1` / `ShoppingTooltip2`).
- **Live upgrade comparison**: shows the score difference against your currently equipped item(s), e.g. `(+20.0)` in green, `(-10.0)` in red, or `(=)` in gray.
- **Smart slot handling**:
  - Compares 2H staves (`INVTYPE_2HWEAPON`) against the **sum** of equipped Main Hand + Off-Hand (`slots 16 + 17`).
  - Compares off-hands (`INVTYPE_HOLDABLE`) against your equipped 2H staff when holding a staff (no false positive against empty slot 17).
  - Compares rings and trinkets against both equipped slots at once (e.g. `(+12.0) / (-5.0)`).
  - Excludes non-Priest ranged weapons (`INVTYPE_RANGED`) and shields (`INVTYPE_SHIELD`); includes wands (`INVTYPE_RANGEDRIGHT`).
- **Locale-independent & zero-overhead**: uses native `GetItemStats` with a reused wiped table (`0` dependencies, `0` `SavedVariables`, no tooltip text parsing).
- **Duplicate-line guard**: prevents duplicate tooltip lines on double `OnTooltipSetItem` triggers and resizes `ItemRefTooltip` via `tooltip:Show()`.

## Current Weights (Holy Priest, WotLK 3.3.5a)

Balanced for full Holy talents (`Spiritual Guidance`, `Spirit of Redemption`, `Meditation`, `Holy Concentration`, `Surge of Light`):

| Stat / Socket | Weight | Notes |
|---|---:|---|
| Spell Power (`SPELL_POWER` / `SPELL_HEALING_DONE`) | `1.00` | Base throughput |
| Spirit | `0.90` | SP conversion + in-combat regen |
| Intellect | `0.75` | Mana pool, Replenishment, crit |
| Crit Rating (`CRIT` / `CRIT_SPELL`) | `0.70` | Holy Concentration, Surge of Light, Inspiration |
| Haste Rating (`HASTE` / `HASTE_SPELL`) | `0.60` | Moderate weight to avoid mana drain |
| MP5 (`POWER_REGEN0` / `MANA_REGENERATION`) | `0.15` | Tie-breaker only (does not scale with buffs/talents) |
| Red / Prismatic Socket (`EMPTY_SOCKET_RED` / `EMPTY_SOCKET_NO_COLOR`) | `23.0` | `+23 SP` epic gem |
| Blue Socket (`EMPTY_SOCKET_BLUE`) | `21.0` | `+12 SP / +10 Spirit` epic gem |
| Yellow Socket (`EMPTY_SOCKET_YELLOW`) | `19.5` | `+12 SP / +10 Int` epic gem |
| Meta Socket (`EMPTY_SOCKET_META`) | `40.0` | Insightful Earthsiege / Ember Skyflare |

Unused stats (Hit, Expertise, Strength, Agility, etc.) weight `0` automatically.

## Install

Copy `StatScore` into `Interface\AddOns\`.

## Known Limitations

- Evaluates base stats and empty socket potential via `GetItemStats`; does not score trinket procs, set bonuses, socket color bonuses, enchants, or already-inserted gems.
- Does not filter by localized armor type (the game itself indicates unusable armor in red).
- Weights are edited directly in `StatScore.lua` (`WEIGHTS` table).
