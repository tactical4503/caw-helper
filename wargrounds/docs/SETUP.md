# Open and test WARGROUNDS in Roblox Studio

## Quickest way: open the place file

1. Install Roblox Studio: https://create.roblox.com/docs/studio/setup
2. Double-click `WARGROUNDS.rbxl` (or File > Open from File).
3. Press **F5** (Play). After a 12-second lobby you arrive outside the hotel.

Controls: **E** use or speak, **F** inspect or study, **N** notebook, **Q** examine the floor,
**Shift** hurry, **V** strike, **R** coil pistol, **G** envelope.

## Test with several players

In the **Test** tab choose **Server & Clients**, pick 2 to 4 players and start. Studio opens one
window per player. Details: https://create.roblox.com/docs/studio/testing-modes

## Skip the waiting (Studio only)

Select **Workspace**, then add attributes in the Properties window before pressing Play:

| Attribute | Type | Effect |
| --- | --- | --- |
| `ForceObjective` | string | Your objective: `contract`, `investigate`, `protect`, `retrieve`, `broker` or `errands` |
| `Seed` | number | The same evening every time |
| `MatchSeconds` | number | Match length (normally 540) |

## Edit the code

1. Install Rojo and its Studio plugin: https://rojo.space/docs/v7/getting-started/installation/
2. In this folder run `rojo serve`, then press **Connect** in the Rojo plugin in Studio.
3. Edits under `src/` appear in Studio. Run `rojo build -o build/WARGROUNDS.rbxl` for a fresh file.

Automatic checks: `tools/check.sh` (needs `rojo`, `stylua`, `selene`, `lune` and `node`).

## First Studio checklist

The automatic tests use a simulated Roblox. These still need a person in Studio:

- [ ] Guests stand and walk naturally; coats and hats stay attached
- [ ] Doors, portrait and trolley move with all their pieces
- [ ] The hotel is bright enough to read and dark enough to feel like a storm
- [ ] Rain, lightning and the steelborn's red mist are visible
- [ ] Frame rate is acceptable, especially on a phone (Test > Device Emulator)
- [ ] Two players each see only their own objective
