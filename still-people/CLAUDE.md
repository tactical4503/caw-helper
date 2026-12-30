# STILL PEOPLE: working notes

Godot 4.8, GDScript, Compatibility renderer. The game is this folder; the repository root is a different project, leave it alone.

## Rules
- Nothing fake: every button works, every claim in `docs/CHECKLIST.md` came from a run.
- Never alter the approved faces (`Recipe` face data, `assets/tex` face atlas) or the title VACANT.
- Contracts always have several ways through, and at least one without violence.
- Target is an i5-7500T with Intel HD 630 at 30 FPS. Watch draw calls (`tests/look`), keep under 220.
- New art comes from Blender scripts or Higgsfield, and gets a line in `docs/ASSETS.md`.
- The repository is public. No personal details, no story bible, no original art archive.

## Every change
1. `python3 tools/fixinfer.py` compiles everything and prints what is wrong.
2. `tools/par.sh /tmp/shots 110 "town day" "story fight" pad` runs tests side by side; three at a time is right for four cores.
3. Look at the screenshots. Passing tests have hidden people sitting backwards.

| Test | Covers |
|---|---|
| `story fight / perform / returned` | the opening and Contract 01, three endings, saves, rehearsal |
| `town day / night / laws / rivals / race` | clock, events, errands, homes, laws, instruments, weapons, duels |
| `town supper toast / reel / fight / called` | Contract 02, four endings |
| `play1 senses cam` | movement, doors, stealth, camera |
| `pad folder screens creator hudcheck talkcam` | interface, controller only, layout |
| `look seats stand lineup faces bodies sizes booth` | pictures to judge by eye |

## GDScript traps met here
- `else` after a line holding a nested one-line `if` binds to the inner one. `tools/lint_else.py` finds these.
- Everything after `if x: a; b` on that line belongs to the `if`, and it cannot be continued by an indented block.
- Godot eats mesh names ending in `_wheel`, `_col`, `_vehicle`.
- `await get_tree().physics_frame` returns before nodes are processed: hold a test input for two.

## Voice
Dry, plain, specific. People explain the impossible the way they explain a parking rule. No jargon, no quips.
