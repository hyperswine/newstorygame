# Style and safety audit · 7 December 2026

Kind: catalogue only. No code was changed in the audit, and this pull request adds documentation only. It is the per-repo extract of a survey of the hyperswine fpr/Sol trees (ARI-53), measured against fprisc's own style docs.

Scanned from this repo's origin default branch at `5454a92417fb` (`5454a92417fb72b3807413ec7289115a1e822b05`), 6–7 December 2026, Australia/Sydney (AEDT, UTC+11).

## Summary

Newstorygame produced **30** findings (3 high, 5 med, 22 low) across 19 `.fpr` files. The high items are three blanket `unsafe …` headers (`models/art/art.fpr`, `project.sol`, `src/newstory.fpr`). The tree is otherwise relatively measured: **56** measures and **56** preconditions.

The largest low-severity cluster is naming: **17** snake_case function names (many in `models/art/art.fpr`). There are 4 functions of 60 lines or more (`fxEnt`, `tick`, and two in tests) and one hand-rolled list walk.

| severity | findings |
|---|---|
| high | 3 |
| med | 5 |
| low | 22 |
| **total** | **30** |

| category | high | med | low | total |
|---|---|---|---|---|
| `unsafe-blanket` | 3 | 0 | 1 | 4 |
| `unsafe-sig` | 0 | 2 | 0 | 2 |
| `hand-recursion` | 0 | 0 | 1 | 1 |
| `effects-coverage` | 0 | 0 | 1 | 1 |
| `duplicate-helper` | 0 | 1 | 0 | 1 |
| `long-function` | 0 | 2 | 2 | 4 |
| `naming` | 0 | 0 | 17 | 17 |

Scanner totals for this repo (line or file counts, not finding rows):

| measure | count |
|---|---|
| `.fpr` files | 19 |
| `.sol` files | 3 |
| Explicit `: unsafe` signatures | 9 |
| `measure` lines | 56 |
| Precondition lines | 56 |
| `error` calls | 3 |
| Headerless `.fpr` files | 16 |

## Style basis

The ideal style is taken from fprisc's own docs and from its best-written modules (`core/prelude.fpr`'s blessed list schemes, `std/list.fpr`'s measured range schemes). These pages live in [hyperswine/fprisc](https://github.com/hyperswine/fprisc):

| Source | Rule |
|---|---|
| [`docs/archive/2026-09-02-DESIGN_PATTERNS.md`](https://github.com/hyperswine/fprisc/blob/main/docs/archive/2026-09-02-DESIGN_PATTERNS.md) §5 | Recursion schemes and `\|>` wherever possible. Explicit recursion is the exception and should be justifiable on the spot. Prefer builtin composition; do not spam helpers. |
| DESIGN_PATTERNS §2–§4, §6 | Data-last argument order so values pipe; one config record with `Module.defaults`; MVU, with effects as data returned from `update`; `Str.*` over bare HAL names (D1, proposed); one spelling per operation (D2). |
| [`docs/2026-11-29-STYLE-SWEEP.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-11-29-STYLE-SWEEP.md) | Receive loops belong on `Sys.loop`; two-arm Bool `case` becomes `if`; drop blanket `unsafe module.` headers; replace prelude aliases with std. |
| [`docs/2026-09-19-PROFILES.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-09-19-PROFILES.md) | `unsafe base.` is the blanket marker; `profile base, effects.` turns on effects and coeffects; a file with no header is Base. |
| [`docs/2026-11-29-PRECONDITIONS-SWEEP.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-11-29-PRECONDITIONS-SWEEP.md) | Turn argument-validation `Err` into preconditions; replace `unsafe` structural walks with `measure`. |
| [`docs/2026-12-02-SURFACE-ERGONOMICS-IMPACT-ANALYSIS.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-12-02-SURFACE-ERGONOMICS-IMPACT-ANALYSIS.md) | Prefer measured `List.foldRange` / `mapRange` / `buildRange` (and the planned `Int.foldRange` / `Int.times`) over hand loops. |
| [`docs/2026-11-25-STDLIB-DEPRECATIONS.md`](https://github.com/hyperswine/fprisc/blob/main/docs/2026-11-25-STDLIB-DEPRECATIONS.md), `compiler/Infer/Builtins.hs:86` | Deprecated std module aliases were removed in v0.17.0. `intMax` / `intMin` are refused in new commits (Int is arbitrary-precision in v1.0). |

## Findings

Findings are grouped by category, then by severity. A category with 40 or fewer rows is shown in full; larger ones give the count and the highest-severity examples. Every count below was taken from the audit tables; nothing was invented.

### `unsafe-blanket` (4: 3 high, 1 low)

A file-level `unsafe program/module/base/extbase` header marks every binding unsafe and hides real unsafety (STYLE-SWEEP, PROFILES).

Default suggested fix: Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `models/art/art.fpr:2` | high | Blanket `unsafe module.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |
| `project.sol:3` | high | Blanket `unsafe program.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |
| `src/newstory.fpr:12` | high | Blanket `unsafe program.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |
| `tests/game.fpr:10` | low | Blanket `unsafe program.` marks every binding unsafe and hides real unsafety | Move to `profile base, effects.` and give only the genuinely unsafe functions explicit signatures | M |

### `unsafe-sig` (2: 2 med)

Functions that carry an explicit `: unsafe` signature. Prefer a `measure` or precondition so the checker can prove the function, or a measured std scheme.

Default suggested fix: Give each a `measure`/precondition so the checker proves it, or move it behind a measured std scheme

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `src/game.fpr:29` | med | 1 function(s) carry explicit `: unsafe` signatures (first at this line) | Give each a `measure`/precondition so the checker proves it, or move it behind a measured std scheme | M |
| `src/world.fpr:52` | med | 8 function(s) carry explicit `: unsafe` signatures (first at this line) | Give each a `measure`/precondition so the checker proves it, or move it behind a measured std scheme | M |

### `hand-recursion` (1: 1 low)

A list walked by explicit recursion (`Nil` / `::`) where a fold, map, filter or measured scheme fits (DESIGN_PATTERNS §5).

Default suggested fix: Express as `List.fold`/`List.map`/`filter` (or a measured scheme); keep explicit recursion only when justified

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `tests/game.fpr:560` | low | `count` walks a list by explicit recursion (Nil / ::) | Express as `List.fold`/`List.map`/`filter` (or a measured scheme); keep explicit recursion only when justified | S |

### `effects-coverage` (1: 1 low)

How many files opt into `profile base, effects.` and how many effect, coeffect or pure annotations exist.

Default suggested fix: Move libraries to the effects profile and annotate effects/coeffects, narrowest first

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| (repo) | low | 0 of 19 .fpr files are on `profile base, effects.`; 0 effect/coeffect/pure annotations in total | Move libraries to the effects profile and annotate effects/coeffects, narrowest first | L |

### `duplicate-helper` (1: 1 med)

The same top-level name is defined in three or more non-test files. Some hits are sibling modules that share an API name (`open`, `stop`); treat the raw count as an upper bound.

Default suggested fix: Keep one definition in a shared module (or use the std/prelude one) and import it

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `models/art/art.fpr` | med | `meshes` is defined in 3 files: models/art/art.fpr, models/gear/gear.fpr, models/ramp/ramp.fpr | Keep one definition in a shared module (or use the std/prelude one) and import it | M |

### `long-function` (4: 2 med, 2 low)

A function whose definition spans 60 lines or more.

Default suggested fix: Split into named steps / a `|>` pipeline of smaller functions

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `src/scene.fpr:551` | med | `fxEnt` spans 64 lines | Split into named steps / a `\|>` pipeline of smaller functions | M |
| `src/world.fpr:53` | med | `tick` spans 77 lines | Split into named steps / a `\|>` pipeline of smaller functions | M |
| `tests/game.fpr:47` | low | `checkTrip` spans 79 lines | Split into named steps / a `\|>` pipeline of smaller functions | M |
| `tests/game.fpr:595` | low | `main` spans 153 lines | Split into named steps / a `\|>` pipeline of smaller functions | M |

### `naming` (17: 17 low)

A snake_case function name; the corpus uses camelCase.

Default suggested fix: Rename to camelCase

| file:line | severity | what's wrong | suggested fix | effort |
|---|---|---|---|---|
| `models/art/art.fpr:5` | low | `courier_coat` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:10` | low | `courier_cap` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:20` | low | `ram_armor` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:36` | low | `ram_horn` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:41` | low | `ember_leaf` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:44` | low | `wind_cloud` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:67` | low | `blade_trail` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:71` | low | `effect_spark` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:74` | low | `bellroot_trunk` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:86` | low | `iona_helmet` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:96` | low | `cloud_tower` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:117` | low | `cloud_stream` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:123` | low | `cutaway_vein` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:127` | low | `cutaway_chip` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:130` | low | `pipe_section` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:181` | low | `thorncap_crown` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |
| `models/art/art.fpr:190` | low | `thorncap_pod` is snake_case; the corpus names functions in camelCase | Rename to camelCase | S |

## Cross-repo items that affect this repo

- The blanket `unsafe program.` / `unsafe module.` headers match the pattern in qos desktop apps, terra-ii `design/`, and dungeon `project.sol`.
- The tree already uses measures more densely than qos (56 measures in 19 `.fpr` files). No cross-repo pin or deprecated import was found.

## Suggested pre-v1 fix order

This is a suggested order only. Nothing in this pull request implements it.

1. **Replace the three blanket headers (M).** `models/art/art.fpr`, `project.sol`, `src/newstory.fpr`.
2. **Rename snake_case functions (S).** 17 names, many in `models/art/art.fpr`.
3. **Split long functions (M).** `src/world.fpr` `tick` (77), `src/scene.fpr` `fxEnt` (64), plus the two test functions.
4. **The one list walk (S).** `tests/game.fpr:560` `count`.

## What was not checked

This catalogue is a mechanical scan plus a sampled fpr 0.18.0 (`84102710`) `--editor-json` pass, and a read of the sites that scan highlighted. It is not a proof, and it is not a runtime test.

**Out of scope for every repo in the survey**

- Mac-only code paths and macOS launchers.
- Native, QEMU and hardware runtime behaviour.
- The Playground archive (652 files, counted only, not catalogued).
- Haskell sources (the fprisc compiler, neomusic, NeoProlog, simple-risc) and other non-fpr/Sol languages.
- Docs snapshots and generated store blobs under `.fpr/`.

**Limits of the scan itself**

- `duplicate-helper` counts any name defined in three or more non-test files, so sibling modules that share an API name (`open`, `stop`, `build`) inflate the total. Treat it as an upper bound.
- List-walk and counting-loop checks match code patterns (a self-recursive definition with `Nil`/`::`, or `+ 1` against a bound). They do not understand when a function is the scheme layer itself (prelude primitives are marked as such where they appeared).
- Dead-code sampling looked only at qos `programs/mods` + `std/` and terra-ii `src/`. A name used from another repo would show up as unreferenced here.
- Compiler type errors from the audit harness were discarded as unreliable (`fpr --stdcheck` still passes those std modules). Only SafetyError results from a root check of fprisc `std/` are reported, and only 53 of 86 std modules returned results in that pass.

- Playtest / runtime behaviour was not exercised.

---

Effort key used in the tables: **S** = minutes to an hour, **M** = a focused session, **L** = a multi-PR change. Severity is scaled by file role (library and app code higher; tests, benches and examples lower).
