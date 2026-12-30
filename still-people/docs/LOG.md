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
- **One plan for the town.** Roads, plots, map screen, footways, street names and sounds are all read from `plan.gd`.
- **Timetables became journeys.** A line in a table was cheap but nobody was ever seen arriving. Now everyone walks, and only the near ones pay for a body.
- **Rooms before crowds.** Families were first given one room and stood in its corner facing the wall. Kitchens and bedrooms fixed what more animation would not have.
- **Old files never said which room.** The outlines of the 0.3.0 rooms ship with the game (`assets/rooms_030.json`) so those files open in the right place.
