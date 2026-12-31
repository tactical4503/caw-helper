# WELLER HOUSE

An animated series. Its story is separate from the game's. It borrows the game's building kit, skeleton and textures as tools and changes none of them. The story is not in this repository.

## Rules

- 24 fps. Drawn at the game's pixel size, enlarged four times with square pixels: 480 x 360 to 1920 x 1440, and 270 x 480 to 1080 x 1920. The tall picture is its own camera, never a crop.
- Nothing reads the clock. Any frame can be rendered alone. The odd shadow edge may differ by a shade too small to see.
- One model each for Hollis, Hal and Wireman, built from the approved reference sheets. Hal has one set. Do not redraw them.
- No paid generation.

## What is here

| | |
|---|---|
| `lib/take.gd` | Runs a shot frame by frame and writes PNGs |
| `lib/actor3.gd` | Poses a game skeleton from hand, foot and head targets |
| `lib/wires.gd` | Cables with weight |
| `lib/person.gd`, `lib/wireman.gd` | The cast |
| `lib/gait.gd` | Walking with planted feet |
| `lib/house9.gd`, `lib/kitchen9.gd`, `lib/cellar9.gd`, `lib/outside9.gd`, `lib/street78.gd`, `lib/newsroom.gd` | The sets |
| `episodes/ep1_v2/desk`, `desk_end` | Episode One, current version. The Weller Report, 0:00 to 0:15 and 1:20 to 1:30, 360 and 240 frames |
| `episodes/ep1_v2/house` | 0:15 to 1:11, one take, 1344 frames |
| `episodes/ep1_v2/yard` | 1:11 to 1:20, 216 frames |
| `lib/fridge9.gd`, `lib/phone9.gd` | The refrigerator that opens and the kitchen telephone |
| `episodes/ep1/kitchen` | Episode One, first version, 0:12 to 0:44, 768 frames |
| `episodes/ep1/maintenance_poc` | 0:44 to 0:59, 360 frames |
| `episodes/ep1/escape` | 0:59 to 1:18, 456 frames |
| `episodes/ep1/lawn` | 1:18 to 1:30, 288 frames |
| `episodes/wts/ep1_notice` | The Weller Report, 0:00 to 0:12, 288 frames |
| `shots/sheet` | Character sheets |
| `lib/guard.gd`, `shots/guard` | The crossing guard, approved, and his study sheet |
| `lib/avenue9.gd`, `shots/freeze` | A rough street and a timing test. Not final |
| `lib/guard2.gd`, `shots/guard2`, `shots/freeze2` | A second study of the guard and a restaged street. A proposal; the first is unchanged |

## Rendering

```
series/tools/render.sh res://series/episodes/ep1/maintenance_poc.tscn out/ep1_43 43 4
N=288 series/tools/render.sh res://series/episodes/wts/ep1_notice.tscn out/wts_43 43 2
python3 series/tools/join.py out/EP1_43 out/wts_43:288 out/kitchen_43:768 out/ep1_43:360 out/escape_43:456 out/lawn_43:288
python3 series/tools/master.py out/EP1_43 mix.wav series/episodes/ep1/captions.json out/EP1 90
```

`tools/look.sh` draws every nth frame of a shot, four jobs at once, for a contact sheet.

`43` or `916` picks the picture. Run it again to resume. `render.ps1` is the Windows version and has not been run on Windows. Four software-rendered jobs on four cores took 75 seconds for 360 frames, with no graphics card.

Passing `360 359` as the first and last frame to the Episode One scene draws nothing and writes `tracks.json`, the camera path the sound mix follows.

The current version is tall only. Join it in this order: `desk` 360, `house` 1344, `yard` 216, `desk_end` 240. Then copy frames 811 to 846 over 2016 to 2051. That is the tape Hal plays, and it has to be the same picture.

A surface takes eight lights at most and drops the rest without saying so. `house.gd` puts out the ones that cannot be seen. A single frame can look right when the full run does not, so check the run.

## Not done

Episodes after the first wait for review.
