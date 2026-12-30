# Verified checklist

Version 0.4.0. All runs were on Linux with a software renderer, simulated input and no sound device. "Driven" means a scripted player did it in the real game; "seen" means a person-sized look at the screenshots.

| What | Test | Result |
|---|---|---|
| Opening, Office, Contract 01 by force | `story fight` | 33/33 |
| Contract 01 by bowling the perfect game | `story perform` | 34/34 |
| Contract 01 returned, saves, rehearsal | `story returned` | 45/45 |
| Contract 02: toast, reel, fight, called off | `town supper ...` | 14, 12, 16, 12, all passed |
| Day: clock, timetables, errands, escort, news | `town day` | 36/36 |
| Night: homes, sleepers, dens, events | `town night` | 25/25 |
| Twelve borrowed laws, instruments, weapons, flares | `town laws` | 34/34 |
| Sixteen kinds, 18 powers, 32 evolutions, fittings, leap and slide | `kinds a`, `b`, `c`, `moves` | 40, 31, 31, 20, all passed |
| All 17 weapons do what their card says | `arms swing` | 18/18 |
| Weapons left about town, the last two powers | `arms finds` | 15/15 |
| Fitting booth: search, filters, materials, paint, compare, saved looks | `bench` | 41/41 |
| Every catalogue entry is a different shape | `cat` | printed per sheet |
| Six rivals: duels, friendship, allies | `town rivals` | 32/32 |
| Race with Penny, losing a duel, VACANT | `town race` | 8/8 |
| Doors, stairs, movement | `play1` | 10/10 |
| Sight, hearing, light, search | `senses` | 21/21 |
| Camera near walls | `cam` | 2/2 |
| Menus with a controller only: d-pad reaches every control, B always leaves | `pad` | 41/41 |
| Creator edits, undo, import and export | `creator` | 15/15 |
| Folder tabs, screens, overlay overlap, conversation camera | `folder screens hudcheck talkcam` | 21, 2, 13, 9, all passed |
| Approved faces: 97 parts identical to the frozen record | `faces` | passed |
| Text sizes and layout on 21 screens | `sizes` | 22/22 |
| Sitting, sleeping, skirts, weapons in hand, furnished den, mask stands, 18 of the cast | `look seats stand lineup` | seen |
| Packed game data started outside the project, new game, street, folder, save | by hand | seen |

Not verified: see KNOWN_ISSUES.md. The creator test prints one JSON error on purpose; it feeds in a broken file.
| Every building to every other: 78 places, 3,003 pairs, plus 600 routes by pavement | `routes` | none cut off |
| A full day in nine parts: visible appearances, disappearances, failed routes, stuck people | `daylong` | 0, 0, 0, and 4 that freed themselves |
| Shops, bank, honesty tins, cupboards, arcade | `errand shops` | 27/27 (25 when a keeper is on a break) |
| Ten kinds of town event, joined and missed | `errand events`, `errand missed` | 31/31, 8/8 |
| Three files saved by the real 0.3.0 build: same room, same furniture | `oldsave` | 17/17 |
| Families eating, resting, dressing and sleeping in their own houses | `inside` | seen |
| Eleven fixed cameras at morning, noon, dusk and night | `views` | seen |
