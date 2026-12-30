# WELLER HOUSE

An animated series set in the game's world. It reads the game's own kit, skeleton and textures and changes none of them. The story is not in this repository.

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
| `lib/house9.gd`, `lib/street78.gd`, `lib/newsroom.gd` | The sets |
| `episodes/ep1/maintenance_poc` | Episode One, 15 seconds, one take |
| `episodes/wts/ep1_notice` | The Weller Report, 12 seconds |
| `shots/sheet` | Character sheets |

## Rendering

```
series/tools/render.sh res://series/episodes/ep1/maintenance_poc.tscn out/ep1_43 43 4
N=288 series/tools/render.sh res://series/episodes/wts/ep1_notice.tscn out/wts_43 43 2
python3 series/tools/master.py out/ep1_43 mix.wav series/episodes/ep1/captions_poc.json out/EP1 15
```

`43` or `916` picks the picture. Run it again to resume. `render.ps1` is the Windows version and has not been run on Windows. Four software-rendered jobs on four cores took 75 seconds for 360 frames, with no graphics card.

Passing `360 359` as the first and last frame to the Episode One scene draws nothing and writes `tracks.json`, the camera path the sound mix follows.

## Not done

Everything after these two pieces waits for review.
