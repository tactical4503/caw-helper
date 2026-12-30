# Performance

Target: 30 FPS on an i5-7500T with Intel HD 630. **It has not been run there.** These are costs measured with `tests/look` on a Linux container without a graphics card, so frame rate itself says nothing.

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
