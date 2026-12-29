# Interface rules

The interface is the Carbon Hill land office after dark: carbon paper, hairlines, one red stamp. Code: `scripts/ui/ui_kit.gd`.

## Type
| Role | Face | Used for |
|---|---|---|
| `title`, `name`, `heading`, `sub` | Shippori Mincho B1 | headings, people, menu entries, narration |
| `place`, `boss`, `numeral` | Six Caps | first arrival at a place, the fight bar, contract titles, VACANT |
| `body`, `speech`, `small`, `label`, `note`, `warn` | Barlow Semi Condensed | anything you read |
| `wire`, `stat`, `tiny` | DotGothic16 | the Receiver, numbers, form marks |

All are SIL Open Font License (`assets/fonts/LICENSE-*`). Every size passes through `Ui.fs()`, so the Text size setting reaches it.

## Colour
Bone is information. Sodium amber is something to act on. Stamp red is danger or a decision. Phone teal belongs to the Receiver. Ash is quiet. Paper green appears only on real documents.

## Overlay regions
Top left: objective. Top right: news. Top centre: who is looking. Lower centre: speech, then the fight. Bottom left: health and stamina. Bottom right: what you carry. The prompt sits on the object. `tests/hudcheck` fails if two regions touch or anything leaves the safe margin.

## News
`Game.tell(text, kind)`. Repeats fold together, three show at once, and during a fight or a conversation only `warn` gets through (`scripts/ui/notices.gd`).

## Adding a person
Add them to `People.D` with a title, colour, display face, speech rate and facts. `ui.introduce(id)` plays the full introduction once per file. Ordinary residents skip it and get their name in conversation only.
