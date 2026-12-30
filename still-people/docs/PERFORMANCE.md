# Performance

Target: 30 FPS on an i5-7500T with Intel HD 630. **It has not been run there.** There is a speed test you can run yourself: number 4 in the launcher, or Settings, Picture. It plays five busy places for about 80 seconds, saves over nothing, and writes `speed_test.txt` next to the save files. F3 shows the live numbers while you play.

## 0.5.0 against 0.4.0

The same speed test on the same machine: a Linux container drawing in software, 270-line world, 960 x 540 window. The frame rates only mean something against each other.

| Scene | Frame before | after | Draws before | after | Triangles before | after |
|---|---|---|---|---|---|---|
| Alder Street, 8 in the morning | 79.4 ms | 53.5 ms | 212 | 187 | 200,186 | 120,687 |
| A full diner at lunchtime | 60.0 ms | 50.0 ms | 142 | 135 | 132,711 | 98,569 |
| Six against one | 78.3 ms | 63.7 ms | 225 | 205 | 213,530 | 139,283 |
| Eight powers at once | 92.7 ms | 75.6 ms | 223 | 218 | 206,978 | 149,665 |
| Orchard Street, leaving for work | 67.9 ms | 50.0 ms | 190 | 166 | 150,573 | 96,062 |

Memory went up by 23 MB, which is the plainer copies of people and buildings. The same number of people are about, and as many of them are thinking.

The table was taken straight after the performance pass. The finished 0.5.0 and 0.4.0 were run again one after the other in a real-time window: 80 against 92 ms, 77 against 84, 116 against 119, 109 against 121, 82 against 86. The container was slower and noisier that day, so read only that the finished version is no slower in any scene. Draws were 200, 152, 233, 234 and 162. Game code alone (`tests/cost`, nothing drawn) is about 4.6 ms a frame in both.

What changed:

- People further than about 15 m wear a body with a quarter of the triangles. Shadows always use it.
- Buildings past about 33 m swap to walls without the fine grid that vertex light needs up close.
- Small things (tins, letterboxes, house numbers) thin out and vanish by 46 m. Loose objects go by size.
- Effects share their materials, and each kind is drawn once behind the loading fade, so the first blow of a fight no longer stalls while a shader is built.

## Older measurements, 0.3.0 against 0.4.0

Fixed cameras (`tests/views`), 11.00 in the morning, before and after the town was rebuilt:

| View | Draws before | after | Triangles before | after | People before | after |
|---|---|---|---|---|---|---|
| Alder Street west | 93 | 170 | 72,536 | 187,623 | 1 | 6 |
| Alder Street middle | 46 | 146 | 42,656 | 184,635 | 0 | 6 |
| Alder Street east | 95 | 185 | 58,470 | 210,752 | 0 | 5 |
| Toward Jubilee Lanes | 21 | 75 | 17,490 | 64,277 | 1 | 2 |
| Orchard Street west | 135 | 154 | 88,296 | 157,025 | 4 | 4 |
| Orchard Street east | 120 | 142 | 82,080 | 145,054 | 3 | 3 |
| Orchard Street middle | 64 | 107 | 42,892 | 113,746 | 2 | 6 |

Heaviest seen: Ellery yard, 232 draws, 185,000 triangles. Busiest street: Alder Street at 8.00, 187 draws, 220,000 triangles. **The town costs about twice what it did.** That should suit the target, but only a run on it will tell.

People cost 130 to 200 ms of one processor core per second of play here, drawing not included. At most 28 neighbours have bodies at once; the rest are walked along the map as points. Memory stayed level over 4.5 simulated hours.

Hitches: over 25 ms, 71 frames in two simulated hours became 1. Each came from work done all at once (checking every window, rebuilding a person already built, relighting). It is now shared out or done on another thread.

Why it should be cheap: the world is drawn at 270 lines, light is baked into vertices, interiors you are not in are hidden, people beyond 66 m have no body.

If it is slow: Settings, Picture, World detail 240 lines. Then try launcher option 2.
