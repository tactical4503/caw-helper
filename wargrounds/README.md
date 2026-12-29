# WARGROUNDS

A Roblox prototype of social deduction without a vote: guests with secret objectives share a
luxury hotel during a thunderstorm. **Start with [docs/SETUP.md](docs/SETUP.md).**

| Where | What |
| --- | --- |
| `src/shared` | Map, decoration, species, tunable numbers, network messages |
| `src/server/Sim` | The rules. Pure and server-only: secrets never leave here |
| `src/server/World` | Builds the hotel, objects and guests |
| `src/client` | HUD, notebook, rain, footprints, results |
| `tests` | Map, rules and simulated multiplayer tests |

To replace the built-in architecture with finished art, put a model named `Hotel` in Workspace.

## Known limits

- Everything is sculpted from Roblox primitives; there are no custom meshes, sounds or animations yet.
- About 6,000 parts are built for the hotel and guests. Mobile performance has not been measured.
- Players control their own movement, so speed and teleport checks are needed before release.
- Roblox shows every client which character belongs to which player, so a modified client could
  identify players. Hiding this needs a different character system.
- Preset testimony lines must move to Roblox Quick Words by May 2027:
  https://create.roblox.com/docs/chat/guidelines
- No saved progression.
