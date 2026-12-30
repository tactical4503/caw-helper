---
name: playtest
description: Compile STILL PEOPLE, run its play tests side by side and look at the screenshots. Use after any change to scripts, models or textures.
---
1. `python3 tools/fixinfer.py | tail` must end with every script compiling.
2. Pick the tests that touch the change from the table in `CLAUDE.md`. Run at most four at once: `tools/par.sh <empty scratch dir> 110 "town day" "story fight" pad`.
3. Open the PNGs it wrote and judge them: scale, facing, overlap, darkness, cut-off text.
4. For a failure, find out whether the game or the test is wrong before touching either. Never loosen a check to pass.
5. Record anything newly verified in `docs/CHECKLIST.md`.
