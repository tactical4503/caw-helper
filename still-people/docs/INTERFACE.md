# Interface rules

The interface is Weller's own paperwork: file tabs, forms, stamps and old television. Code: `scripts/ui/ui_kit.gd`.

## Type
| Role | Face | Used for |
|---|---|---|
| headings, names, speech | Libre Baskerville | anything with a voice |
| `place`, `boss`, `numeral` | Six Caps | first arrival at a place, the fight bar, VACANT |
| body, labels, buttons | Atkinson Hyperlegible Next | anything you read |
| the prompt and the objective | Barlow Semi Condensed | words that lie straight on the world |
| `wire`, and the key in the prompt | DotGothic16 | the Receiver, keys |

All are SIL Open Font License (`assets/fonts/LICENSE-*`). Every size passes through `Ui.fs()`, so the Text size setting reaches it.

## Colour
Ivory is information. Sodium amber is something to act on. Oxide red is danger or a decision. Each also has its own shape, so colour is never the only sign.

## Nothing in a box
On the overlay, words carry their own dark edge and sit on the world. Solid plates were tried and made every screen look heavier. The prompt is a ring on the object, a line, the key, and the words: leave it alone.

## The bar at the foot
Every screen answers four questions: what am I looking at, what does this do, what changes if I choose it, how do I go back. The heading answers the first. The bar at the foot answers the rest: it reads out the control under the pointer or the focus, and always names the way back. The sentence comes from, in order: `Ui.help(control, text)`, the table in `scripts/ui/what.gd` looked up by the words on the control, or its tooltip. A new button needs one of the three.

## Reading size
Body text is 16 to 20 px at 720 lines before the Text size setting.

## Overlay regions
Top left: objective. Top right: news. Top centre: who is looking. Lower centre: speech, then the fight. Bottom left: health and stamina. Bottom right: the seven abilities, then what you carry. Both fade when nothing is happening. The prompt sits on the object. `tests/hudcheck` fails if two regions touch or anything leaves the safe margin.

## News
`Game.tell(text, kind)`. Repeats fold together, three show at once, and during a fight or a conversation only `warn` gets through (`scripts/ui/notices.gd`).

## Adding a person
Add them to `People.D` with a title, colour, display face, speech rate and facts. `ui.introduce(id)` plays the full introduction once per file. Ordinary residents skip it and get their name in conversation only.
