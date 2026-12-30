---
name: add-resident
description: Add a resident or rival to the living town of STILL PEOPLE, with looks, timetable, lines and something to do.
---
1. Add an entry to `Folk.D` (or `Folk.RIVALS`) in `scripts/story/folk.gd`: name, title, colour, home, facts, talk, `day` as `[hour, [mark, clip], ...]` rows. An empty row means asleep out of sight.
2. Every mark must exist: check the `mark(` calls in `scripts/world/orchard.gd`. Clips are `sit`, `bed`, `peer`, `tend`, `talk`.
3. Add their recipe in `Folk.rec()`. Give them one thing nobody else on the street wears.
4. Give them a topic in `Town._topics()` that changes something and is written down with `Game.note`.
5. Run `lineup` and `town day`, and look at them standing next to the others.
