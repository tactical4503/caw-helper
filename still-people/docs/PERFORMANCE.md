# Performance

Target: 30 FPS on an i5-7500T with Intel HD 630. **It has not been run there.** These are costs measured with `tests/look` on a Linux container without a graphics card, so frame rate itself says nothing.

| Place | Draw calls | Triangles | People | Script time per tick |
|---|---|---|---|---|
| Orchard Street, crowd | 99 | 73,799 | 18 | 2.4 ms |
| Orchard Street, west | 168 | 99,899 | 11 | 1.4 ms |
| Sycamore Court | 128 | 99,121 | 11 | 1.4 ms |
| Harkers' dinner | 119 | 89,425 | 12 | 1.5 ms |
| Ellery supper | 145 | 97,669 | 14 | 1.4 ms |
| Alder Street | 154 | 71,523 | 4 | 1.6 ms |
| Ellery yard (heaviest) | 177 | 121,905 | 5 | 1.5 ms |

Changing the hour relights the visible streets in one frame: about 100 ms here, so a small hitch is possible.

Why it should be cheap: the world is drawn at 270 lines, light is baked into vertices, interiors you are not in are hidden, people beyond 46 m are not drawn.

If it is slow: Settings, Picture, World detail 240 lines. Then try launcher option 2.
