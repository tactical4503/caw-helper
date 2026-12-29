// The Receiver's lettering: each row of a glyph slips sideways as if the tracking were off.
shader_type canvas_item;
uniform float amt = 1.0;
void vertex() { float n = sin(TIME * 7.0 + VERTEX.y * 0.9) * sin(TIME * 3.1 + VERTEX.x * 0.02); VERTEX.x += step(0.86, abs(n)) * sign(n) * 5.0 * amt + sin(TIME * 31.0 + VERTEX.y) * 0.4 * amt; }
