# IRON CHOIR — Audit & Fix Roadmap Prompt

Paste everything below the line into a new Claude Code session that has the
`tactical4503/caw-helper` repository attached.

---

You are taking over **IRON CHOIR: DEAD FREQUENCY**, a Godot 4.7 third-person
action game in `iron-choir-godot/` (branch `claude/clever-pasteur-bjmfpj`).
It runs, and 28 headless gameplay tests pass, **but it looks bad**. Your job
is to find everything wrong with it, fix it in priority order, and prove each
fix with screenshots and tests. Work autonomously through every phase. Don't
stop at a plan.

## 0. Ground rules (read first, never break)

- **Honesty.** Never say something works, looks better or was tested unless
  you rendered it, ran it, or measured it in this session. For each claim,
  say *how* you know it.
- **Fixed design.**
  - **Marcus Vane** is fixed. He is a Black man with a large rounded afro,
    dark rectangular sunglasses, an angular face and trimmed facial hair. He
    wears gold jewelry, an off-white tank top, a burgundy-purple long coat
    with gold trim, very baggy dark trousers and chunky black shoes. He
    carries an oversized sword, THE LAST WORD. No dreadlocks, military gear,
    tactical armor or red back object.
  - **The CED officer** is tall, lean, in near-black armor, with a smooth
    helmet and exactly one concentric eye: blue observe, yellow prepare, red
    attack.
  - **The training dummy** is low-poly beige-gray with a cyan face.
- **No missions.** Don't start missions, story or new modes.
- **Keep the combat model and tests.** The combat model is the frame-data
  design ported from `Funny-Bones/ELDEN-RING-Combat-Rewrite`, which is MIT
  licensed. Don't use any Elden Ring data or assets. Re-run
  `tests/sim_test.gd` after every phase; it must stay green.
- **Spending.** Meshy, Higgsfield and any paid generation need the user's
  explicit approval with a credit estimate before the first call. Free
  sources come first: Poly Haven (CC0 textures and HDRIs), ambientCG (CC0),
  Kenney and Quaternius (CC0 models). Record every third-party asset with its
  source URL and licence in `iron-choir-godot/ASSETS.md`.
- **Assets.** Every asset lives inside the repo. Verify every `res://` path
  exists before committing.
- **Commits.** Commit after each phase and push with
  `git push -u origin claude/clever-pasteur-bjmfpj`. No PRs unless asked.

## 1. Context you inherit

- **Tools.** Godot 4.7 is not preinstalled. Download the official Linux
  build into your scratchpad. Render with
  `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/capture_scene.gd -- shots/tmp/scene`.
  That captures the gameplay frame plus survey views and close-ups.
- **Tests.** Run `godot --headless --path . -s tests/sim_test.gd`, and
  parse-check with `GODOT=… tools/check.sh`.
- **Software rendering.** The container renders with llvmpipe, so its frame
  times are meaningless. Judge performance by draw calls, primitives and
  lights, and by the in-game F3 overlay on real hardware.
- **Target hardware.** An i5-7500T with Intel HD 630 at 720p. LOW must run
  there. MEDIUM and HIGH may target better GPUs.
- **Architecture.**
  - `scripts/game.gd` assembles everything.
  - `scripts/world/court.gd` holds the level, built from code boxes with
    collision.
  - `scripts/world/atmosphere.gd` holds the sky, fog and lights.
  - `scripts/world/backdrop.gd` holds the city.
  - `scripts/actors/marcus_rig.gd` is Marcus, built from code primitives and
    posed by IK.
  - `scripts/ui/hud.gd` is the HUD.
  - `tools/gen_textures.py` generates the textures as numpy noise.

## 2. Known problems (diagnosed; confirm each one and find more)

| # | Problem | Root cause |
|---|---|---|
| P1 | Characters look like dolls | Marcus, the officer and the dummy are code-assembled boxes, tubes and blobs, with no sculpted mesh, skin weights or authored animation |
| P2 | Environment looks like grey-box | Every building piece is a plain box: no bevels, trim, ornament, gothic arches or wear |
| P3 | Surfaces look smeared and repetitive | Procedural noise textures: no real PBR detail, edge wear or grime, and obvious tiling |
| P4 | Flat, fake depth | The Compatibility renderer has no volumetric fog, SSAO, SSIL, SSR or SDFGI. The fog is cards |
| P5 | Marcus is a black silhouette in gameplay | The moon faces the camera; no rim or back light separates him from the background |
| P6 | Monotone blue-violet grade | Ambient, fog and moon are all violet; no warm/cold contrast, no focal lighting |
| P7 | Floor sparkles like noise | The roughness map has low-value speckles; the specular reads as static, not wet stone |
| P8 | Scale and composition are off | The obelisk pillars are oversized and plain, the floor kanji is huge, the plaza is empty and flat, there are no props telling a story |
| P9 | Motion is stiff | Procedural IK poses with no blending, anticipation, follow-through or foot planting; the coat springs are crude |
| P10 | No anti-aliasing on default quality | MSAA is HIGH only, and there is no FXAA or TAA on MEDIUM |
| P11 | HUD is functional but plain | Shapes are drawn in code, with no texture, grain or framing ornaments matching the archival-theatrical direction |
| P12 | Smoothness unverified | Camera feel, frame pacing, input latency, hitch sources (shader compiles, particle spawns, `create_tween` per hit) and the officer AI were never tested by hand |

## 3. Phase 1: Audit (no fixes yet)

1. Build and run the game. Capture every view in `tests/capture_scene.gd`.
   Also add views for:
   - a combat moment (mid-swing, with sparks);
   - Marcus locked onto an officer;
   - Marcus on the terrace looking back at the plaza.
2. Look at each image and score these 1–10, with one sentence of evidence
   each:
   - silhouette readability
   - character fidelity
   - material believability
   - lighting and focal point
   - atmosphere and depth
   - colour grade
   - composition and scale
   - HUD
   - animation (judged from a sequence of 8 frames)
3. **Smoothness audit.** Build a `tests/perf_probe.gd` that records per-frame
   time over 600 frames of scripted play: run, roll, attack chain, lock-on,
   gadget pulse. Report the median, the 99th percentile and frames over
   2× the median. Find hitch causes such as first-use shader compilation,
   per-hit node creation and `queue_free` bursts. Count draw calls, lights
   affecting the gameplay frame, and shadow casters.
4. Write `docs/AUDIT.md`. List P1–P12 confirmed or rejected, plus every new
   problem you found, each with evidence (screenshot path, metric) and a
   severity:
   - **S1:** breaks the look or the feel.
   - **S2:** obvious to players.
   - **S3:** polish.

   Commit.

## 4. Phase 2: Renderer, lighting and grade (free; biggest win per hour)

**Renderer tiers**
- **LOW:** Compatibility renderer, for the HD 630.
- **MEDIUM and HIGH:** Forward+ renderer. Set it in `project.godot` and
  choose per tier at launch. Godot can't switch renderer at runtime, so use
  `--rendering-method` in a launcher script or a restart prompt. Document it.

**Forward+ settings**
- **Volumetric fog:**
  - density 0.02–0.04, albedo deep violet
  - emission a faint burgundy
  - `volumetric_fog_length` 64
  - the amber lamps as volumetric light shafts
  - a height falloff so the plaza floor stays clear
- **Lighting effects:**
  - SSAO at radius 1.0 and intensity 2
  - SSIL on HIGH only
  - SSR on wet floor areas only, via a puddle mask
  - SDFGI off on MEDIUM, optional on HIGH
- **Glow:** keep it, with a threshold of 1.0 so only lamps and emissives
  bloom.
- **AA:** FXAA on MEDIUM, TAA plus MSAA 2× on HIGH, FXAA on LOW as well.

**Lighting**
- **Moon:** behind and above the camera's default heading, so it rims
  Marcus. Add a dedicated rim light on Marcus (light cull layer: the
  character only) in cold cyan-white.
- **Lamps:** keep the warm sodium lamps as the key pools. Each pillar lamp
  gets a real omni light with a shadow on HIGH only.
- **Focal light:** a key spotlight on the dummy and arena centre, so the eye
  lands where the fight is.
- **Cross colour:** a burgundy bounce from the south, a cyan accent from the
  gantry.

**Colour grade**
- Build a 3D LUT (a 32³ PNG generated in `tools/`). It crushes the blacks to
  indigo, pushes the highlights toward amber and desaturates the mids by 15%.
  Apply it via `adjustment_color_correction`.
- Add film grain and a subtle vignette in a full-screen shader on MEDIUM and
  HIGH.

**Floor**
- Regenerate the roughness so the base is 0.55–0.7 with large puddle zones
  at 0.08–0.15. No pixel speckle.

**Exit criteria**
- In the gameplay frame, Marcus reads as a clear shape against the
  background.
- Warm and cold zones are both present.
- The fog shows depth layers at 10 m, 40 m and 120 m.
- Tests are green.
- Commit with before/after pairs.

## 5. Phase 3: Materials (free)

- Replace the procedural textures with CC0 PBR sets from Poly Haven or
  ambientCG, at 1K for LOW/MEDIUM and 2K for HIGH, packed into
  `assets/textures/`:
  - worn stone pavers
  - stained concrete
  - painted, chipped metal
  - rusted grating
  - wet asphalt
- **Fight tiling:**
  - a world-space macro variation map (low-frequency albedo and roughness
    multiply)
  - a detail normal at a different scale
  - triplanar with a rotation per object
- **Grime and drip decals** at wall bases and under lamps, using Decal nodes
  on Forward+ and projected quads on LOW.
- **Emissive signage:** keep it, but add glass and plastic housings and a
  faint flicker on two signs only.
- **Exit criteria:** no visible repeat inside the gameplay frame, and wall
  bases are darker than wall tops. Commit.

## 6. Phase 4: Environment art pass

- **Modular kit.** Replace the plain boxes with a modular kit built in code
  or sourced CC0, all with bevelled edges:
  - gothic arch bays with ribbed vaults
  - stepped cornices and buttresses with pinnacles
  - railings with balusters
  - tiled pillar shafts with capitals and lamp brackets
  - pipe runs and cable trays
- **Scale.**
  - Pillars should be about 1.2× Marcus's height in their base detail, with
    the shaft tapering.
  - Shrink the floor kanji to a painted stencil about 6 m wide, partly worn
    away.
- **Storytelling props**, around 40 placed with intent, not scattered:
  - broadcast speakers on poles
  - crates and cases
  - a weapon rack near the dummy
  - CED barricades
  - cables to the relay
  - candles and offerings at the Face shrine
  - litter and paper drifts in corners
- **Silhouette.** Make sure the skyline has three readable depth bands, plus
  one hero landmark (the Face / relay tower) lit so it is always visible from
  the plaza.
- **LOD and batching.**
  - Batch by material, set visibility ranges on props (40 m), and use
    impostor cards for the far city.
  - Target: gameplay frame ≤ 600 draw calls on MEDIUM and ≤ 350 on LOW.
- **Collision.** Keep collision separate and simple. Re-run the traversal
  tests; every route must still pass.
- Commit.

## 7. Phase 5: Characters (needs credit approval; ask once, with an estimate)

**Option A, preferred: generate models**
- **Prepare references.** Front and back for Marcus and the officer, and one
  for the dummy. Use the user's own images if they supply them; otherwise
  ask before generating references.
- **Generate meshes** with Meshy image-to-3D (load the
  `meshy-3d-agent:meshy-3d-generation` skill). Then:
  - remesh to about 25k triangles for Marcus and 15k for the officer
  - auto-rig a humanoid skeleton
  - pull animations: idle, walk, run, sprint, roll, hit reactions, death
- **The sword stays a separate mesh** attached to a hand bone, so the
  combat blade segment is unchanged.

**Option B: no budget**
- Rebuild the code rigs with smoother geometry: subdivided limbs with
  shoulder, elbow and knee shaping; a cloth-like coat as a SoftBody3D on HIGH
  and spring bones otherwise; proper hands; a real face mesh with a beard
  normal map.

**Either way, keep the combat data as the source of truth.** Drive the
weapon arm from `CombatData` sword keys via an IK modifier
(`SkeletonModifier3D` / `TwoBoneIK3D`) layered over the authored animation.
This keeps the drawn blade identical to the hit test.

**Check against the fixed design** at three distances (portrait, gameplay,
far). Render a turnaround sheet and verify every item in section 0.

## 8. Phase 6: Animation and game feel ("make it smooth")

- **Blending.**
  - An AnimationTree with a locomotion blend space (walk/run/sprint by
    speed, strafe when locked on).
  - Blend times: 0.08–0.15 s into attacks and 0.2 s out.
  - Foot IK to the ground on stairs and ramps.
  - Lean into turns, and a stop/skid on hard direction changes.
- **Attack readability.**
  - Hold anticipation 2–4 frames longer on heavies.
  - Smear trails on the blade, already present; improve them with a
    gradient and fade.
  - Hit flash on the enemy for one frame.
  - Directional knockback.
  - Camera FOV punch of 2° on heavy hits.
- **Camera.**
  - Critically damped spring (no lerp-by-delta) with a separate vertical
    lag.
  - Look-ahead in the movement direction.
  - Lock-on keeps both characters in frame using screen-space bounds.
  - Collision recovery with no pops: test by walking along every wall in the
    court.
- **Frame pacing.**
  - Pool sparks, dust, pulse rings and lights instead of creating nodes per
    hit.
  - Precompile shaders at load: render every material once behind a loading
    fade.
  - Physics interpolation on (`physics/common/physics_interpolation`), so
    60 Hz simulation looks smooth at 75, 120 or 144 Hz.
  - No per-frame allocations in `_process` hot paths.
- **Input.**
  - Measure press-to-first-motion-frame latency in the sim test; it should
    be ≤ 2 ticks.
  - Add a dead-zone curve on the sticks and mouse smoothing off by default.
- **Exit criteria:**
  - The perf probe shows 99th percentile ≤ 1.5× median, with no frame over
    2× median after warmup.
  - An 8-frame sequence sheet of the attack chain shows clear
    anticipation, contact and follow-through.
  - Tests are green.
  - Commit.

## 9. Phase 7: HUD and presentation polish

- **Texture the HUD:**
  - a paper/brass archival frame for the portrait
  - an engraved serif title
  - a subtle scanline/grain on the panels
  - burgundy bars with a lit edge and a damage-lag trail (already present;
    tune it)
- **Lock-on reticle:** animate it with the CED eye motif, and add a
  hit-confirm pip.
- **Death screen:** a "SIGNAL LOST" title card with a radio-static
  transition.
- **Pause menu:** real, keyboard and pad navigable, with quality, mouse
  sensitivity, invert-Y and volume, all functional. No fake controls: every
  option must change something you can verify.

## 10. Phase 8: Verification and hand-off

- Re-run the full audit from Phase 1 with the same views and same scoring.
  Put before/after scores and image pairs in `docs/AUDIT.md`.
- **Tests:**
  - `tools/check.sh` reports 0 errors.
  - `sim_test.gd` is all green.
  - The perf probe results are recorded per quality tier, with the draw
    call, light and primitive counts.
- **Asset check.** Every `res://` path exists, and `ASSETS.md` lists every
  external asset with its licence.
- **Final report to the user:**
  - What changed per phase.
  - Scores before and after.
  - What was tested and how.
  - What was not tested, said plainly: real HD 630 performance, gamepad by
    hand, audio, if those still apply.
  - The three highest-value next steps.

## 11. Working method

- Use the same loop every phase: screenshot → diagnose → change one thing →
  screenshot again → keep or revert. Never batch twenty changes blind.
- Prefer the highest-impact fix per hour. If a phase stalls for more than
  about 30 minutes on one problem, note it in `docs/AUDIT.md` and move on.
- Keep `README.md` accurate as you go.
