# Implementation log

- **Renderer.** Compatibility, a 270-line world picture, baked vertex light. The cheapest route to the look and to the target machine.
- **World as code.** Streets come from GDScript kits, so rooms, navigation, marks and light stay in step.
- **People as recipes.** Creator, residents, rivals, dressed dummies and mask stands all use one builder.
- **Interface.** Rebuilt as the land office after dark. Rules in INTERFACE.md.
- **Faces.** All originals frozen; new variety comes from structure, skin, hair and wear.
- **Orchard Street before a third street.** One neighbourhood made deep before the map gets wide.
- **Timetables, not simulation.** Distant people are rows in a table. Costs nothing and cannot drift.
- **Events may be missed.** The consequence is written before the reward, so missing one is also content.
- **Laws have no classes.** Everyone can learn all twelve; each comes from a person, a place or a habit.
- **Dial codes are off the record.** Contracts closed with one on pay no points.
- **Found by looking:** people sat backwards, slept face down and wore skirts like boards while every test passed. `tests/look` and `tests/seats` exist for that.
- **Kinds, not classes.** Sixteen, each one power and one standing rule. An evolution changes what the power does; none is a damage or colour copy.
- **Garments are built, not painted.** `Cuts` holds the geometry; `tests/cat` hashes the meshes and names any two that come out the same.
- **Looks are one line each** in `looks.gd`, so the catalogue can grow without new systems.
