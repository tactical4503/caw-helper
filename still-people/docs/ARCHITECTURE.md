# Architecture

`main.gd` owns the running game: a 270-line world in a SubViewport, drawn through `shaders/screen.gdshader`, with a full-resolution interface on top.

| Part | Files | Job |
|---|---|---|
| Autoloads | `core/lib, cfg, game`, `audio/sfx` | atlases and materials; settings and binds; the save dictionary `Game.s`; sound |
| Light | `core/light_field.gd` | baked vertex light by zone, moving light for people, and `exposure()` which stealth reads |
| World | `world/level, home, kit, orchard, door, usable, dyn` | streets built from code; `marks` name places, `zones` name rooms, `homes` hide interiors you are outside |
| Bodies | `character/recipe, body_builder, wear, clips, character_model` | a recipe becomes one skinned mesh |
| Fighting | `player/fighter, player, laws, echo`, `ai/npc, tricks` | shared combat; twelve laws; senses, squads, guard, flank, retreat |
| Story | `story/story, cast, people, contracts` | the first night, Contract 01, conversation |
| Opening | `story/breakout`, `world/pen` | the night at Weller |
| Missions | `jobs/job, jobs, extra, air, file, down`, `world/below` | work that is not a contract, and the planning page |
| Abilities | `data/abilities`, `powers/*`, `ui/powers_ui` | each ability is a resource; Powers runs it, Book decides who may have it and keeps the seven slots |
| Moving about | `player/moves, climb` | lying flat, hanging, hiding, walls and ceilings |
| Homes | `world/houses, storeys`, `story/doorstep, finds` | every address, how you get in, what is there |
| Standing | `story/legend, hearsay, under`, `character/attire` | what people think, who recognises which coat, what clothes do |
| Living town | `story/town, folk, den, supper` | see below |
| Interface | `ui/shell, hud, ui_kit, notices, creator, stage` | every screen |

## The living town
`Folk.D` and `Folk.RIVALS` are people as data: a recipe, a timetable of marks, facts, lines, a goal. `Town` keeps the clock (36 minutes to a day). Someone more than 46 m away exists only as a timetable row; closer, they are made at the place the timetable says and walk from there. `Town.EV` is the list of timed events. Each has a window; leaving it writes `missed` and that has its own consequences, so nothing waits for the player.

What people see goes through `Game.witness`, `Game.deed`, `Game.rep` and `Town.news`. The paper, radio, television, gossip and Legacy page all read those same lists.

`Locals`, `Days`, `Crowd` and `Walks` are the 86 neighbours: who they are, what today holds, who has a body, and the pavements. `Errands` is shops and searchable things; `Happenings` is the town's own events, booked into people's days. `Plan` is where everything stands. See `town/TOWN.md`.

## Saves
One JSON file per slot, written by `Game.save()` through a temporary file. `Game.fresh()` holds every default, so an old file opens with new fields filled in. Settings live apart in `settings.cfg`.

## A mission
Extend `Job` in `scripts/jobs`: `data()` for the words, `facts()`, `ways()`, `whens()` for the planning page, `asks(id)` and `calls()` for what can be said to people and the telephone, `setup()` for things in the world. State lives in `Game.s.jobs[id]`. `close(how)` pays, writes the news line and frees the marker. Add it to the list in `Jobs.setup` and its endings to `tests/jobs.gd`.

## Adding things
Resident: `.claude/skills/add-resident`. Prop: `.claude/skills/add-prop`. Contract: an entry in `Contracts.D` and a node like `supper.gd`.
