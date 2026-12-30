---
name: add-prop
description: Model a new prop, weapon or mask part for STILL PEOPLE with Blender Python and use it in the world.
---
1. Props go in `tools/blender/props.py`, worn or held things in `tools/blender/gear.py`. Run with a Python that has `bpy`.
2. Build it as a physical thing: thickness, seams, a worn edge, the right material layer. Under 400 triangles unless it is a hero piece.
3. Do not end a name in `_wheel`, `_col`, `_vehicle` or `_rigid`: Godot treats those as instructions.
4. `godot --headless --import`, place it with `k.prop(name, at, yaw)`, then rebake `tools/bake_nav.tscn` if it blocks a path.
5. Photograph it with `tests/look` or `tools/fly.sh`.
