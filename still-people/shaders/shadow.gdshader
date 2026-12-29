// A real projected silhouette, stippled. Altered residents keep casting their HUMAN shadow - the bible's fair clue.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float ground = 0.0; uniform vec2 lean = vec2(0.35, 0.2);
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float h = max(w.y - ground, 0.0); w.xz += lean * h; w.y = ground + 0.018; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0); }
void fragment() { vec2 p = floor(FRAGCOORD.xy); if (mod(p.x + p.y, 2.0) < 0.5) discard; ALBEDO = vec3(0.004, 0.003, 0.008); }
