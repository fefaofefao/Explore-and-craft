shader_type canvas_item;
// Raios girando devagar e retícula crescendo para baixo.
uniform vec3 a : source_color; uniform vec3 b : source_color; uniform vec2 centro = vec2(0.5, 0.3);
varying vec2 px;
void vertex() { px = VERTEX; }
void fragment() {
	vec2 tam = px / max(UV, vec2(0.0001));
	vec2 q = px - centro * tam;
	float an = atan(q.y, q.x) + TIME * 0.05;
	vec3 c = mix(a, b, step(0.5, fract(an / TAU * 14.0)) * 0.55);
	vec2 g = mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707)) * px / 17.0;
	float r = length(fract(g) - 0.5);
	float n = smoothstep(0.35, 1.05, UV.y) * 0.62;
	c = mix(c, b, 1.0 - smoothstep(n - 0.05, n + 0.05, r));
	COLOR = vec4(c, 1.0);
}
