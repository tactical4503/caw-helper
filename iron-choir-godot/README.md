# IRON CHOIR: DEAD FREQUENCY — Godot 4.7 build

A third-person action prototype set in the **Lower Transmission Court**: a
multi-level plaza in a fogbound, late-90s Japanese sci-fi megacity. Marcus
Vane fights a training dummy and CED officers with THE LAST WORD. Missions
are deliberately not started.

> **Provenance.** The original Iron Choir project wasn't reachable from the
> session that built this. It wasn't in any repository this session could
> access, and local folders weren't shared. So this is a **new project**
> built from the written spec and the target frame. The combat
> *architecture* is a port of the MIT-licensed
> `Funny-Bones/ELDEN-RING-Combat-Rewrite`. No Elden Ring game data, timings,
> animations or assets are included. Every frame value here is original.

## Run

Open the folder in **Godot 4.7** (Compatibility renderer) and press Play, or:

```
godot --path iron-choir-godot
```

| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| Move / look | WASD + mouse | L stick / R stick |
| Jump (again at a chevron wall: wall jump; at a ledge: mantle) | Space | A |
| Roll (tap) / sprint (hold) | Shift | B |
| Light attack (in the air: plunge) | LMB | RB |
| Heavy attack (hold to charge) | RMB | LT |
| Guard | Q | LB |
| Lock on / switch target | MMB or Tab / flick mouse | R3 / flick stick |
| Dead Frequency pulse (costs 2 gadget segments) | F | RT |
| Flask | R | X |
| Walk | Alt | light stick tilt |
| Training dummy hostile on/off | T | View |
| Pause · controls · debug overlay | Esc · H · F3 | Start |
| Graphics quality (LOW / MEDIUM / HIGH) | F4 | — |

You can also set the starting quality with `IRON_CHOIR_QUALITY=0|1|2`.

## Layout

```
main.tscn                 root scene (scripts/game.gd builds everything)
scripts/game.gd           assembly, signal wiring, effects, quality, pause
scripts/camera_rig.gd     orbit, smoothing, sphere-cast collision, lock-on framing, shake
scripts/combat/           CombatData (action table, frame data) and CMath
scripts/actors/           Marcus (sim) + MarcusRig (model/animation), Enemy,
                          TrainingDummy, CEDOfficer, HumanoidRig
scripts/world/            Court (level + collision + navmesh), Atmosphere (sky,
                          fog, lights), Backdrop (city), Kit, Batcher
scripts/ui/hud.gd         HUD (live portrait, bars, mode panel, slots, gadget gauge)
scripts/{controls,sfx,log}.gd   autoloads: input map, synthesized audio, log
tools/gen_textures.py     regenerates every texture in assets/textures (numpy)
tools/check.sh            parse-checks every script
tests/sim_test.gd         headless combat + traversal tests
tests/capture_scene.gd    renders the gameplay frame + survey views, prints render stats
tests/capture_marcus.gd   pose contact sheet of Marcus
shots/phase1/             screenshots from this phase
```

All assets are local and original: the procedural textures, synthesized audio
and code-built meshes. There are two OFL fonts, each with its licence next to it.

## Combat model

- **Simulation and input.** A 60 Hz simulation steps 30 fps action frames.
  There is a single-slot input buffer where the newest press wins. Presses
  before an action's `input_from` frame are dropped.
- **Cancels and dodges.** Cancel windows are set per input. Rolls and the
  knockdown have i-frames. Tapping dodge rolls and holding it sprints.
- **Attacks.** Light chain 1→2→3 and a heavy with a charge window: releasing
  in the window gives the quick heavy; holding through it gives the charged
  heavy. Also run, roll, plunge and guard-counter attacks.
- **Hits.** Swept-blade hit detection uses the same sword keys that pose the
  model. Hit-stop applies on both sides. There are four hurt levels (small,
  middle, large, knockdown), with poise.
- **Defence.** Guard has a frontal arc and stamina chip. Guard break triggers
  at zero stamina, and a guard counter follows a block.
- **Enemies.** The dummy has four colour-telegraphed swings. The CED officer
  patrols, observes and chases on the navmesh, and its single eye shows its
  state: blue for observe, yellow for prepare, red for attack. Only one
  officer attacks at a time.

## Tested (this phase)

- **Parse check.** `GODOT=… tools/check.sh` reports 0 errors across all scripts.
- **Headless gameplay tests.** `godot --headless --path . -s tests/sim_test.gd`
  reports **28 passed, 0 failed**:
  - *Combat:* hits land, the buffer chains, newest press wins, hit-stop,
    roll vs sprint, stamina cost, charged vs quick heavy.
  - *Defence:* i-frames, frontal guard, no guard from behind, guard break,
    jumping a low sweep, the hostile dummy dealing damage.
  - *Traversal:* the west ramp, the west stair, the grand stair, the relay
    stair, the high bridge, the tower drop-down, the parapet-gap drop to the
    plaza, both stepping blocks, the jump + mantle onto the East Watch, the
    gap jump, the gantry ramp and wall-jump height gain.
- **Render capture.** `tests/capture_scene.gd` captures under xvfb with
  llvmpipe. This is software rendering, so its frame time (≈215 ms) says
  nothing about real GPUs. Scene counts at the gameplay frame: ≈436 draw
  calls, ≈660 objects, ≈140k primitives.
- **Asset paths.** Every `res://` path and texture name was checked on disk.
  A 120-frame headless run logs no load errors.

## Not tested / known issues

- **Interactive play.** Nobody has played this with a real mouse, keyboard
  or gamepad. Camera feel, mouse sensitivity and target-switch flicks are
  untested by hand.
- **Performance on target hardware.** Not measured on the i5-7500T / HD 630.
  The headless numbers above are software rendering. Use F3 in-game for FPS
  and draw calls, and F4 to drop to LOW: 75% 3D scale and no sun shadows.
- **Audio.** It is synthesized and wired up, but it was never heard: the
  container has no audio device.
- **Wall jumps.** The test shows only a modest gain (peak ≈2.6 m from a
  standing start). Chaining up the shaft probably needs tuning.
- **CED officers.** Their AI is exercised only indirectly: the officers are
  removed in the scripted tests. Combat against several officers hasn't been
  verified.
- **Before/after.** There is no "before" screenshot, because the original
  project couldn't be opened.
