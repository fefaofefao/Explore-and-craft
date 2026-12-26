shader_type spatial;
uniform float festa = 0.4;
void fragment() {
	vec2 q = UV * vec2(64.0, 6.0); vec2 i = floor(q); vec2 f = fract(q) - 0.5;
	float h = fract(sin(dot(i, vec2(12.98, 78.23))) * 43758.5); float h2 = fract(h * 57.3);
	f.y += (abs(sin(TIME * (4.0 + h * 5.0) + h * 20.0)) - 0.4) * 0.28 * festa;
	float cab = smoothstep(0.24, 0.18, length((f - vec2(0.0, -0.18)) * vec2(1.0, 0.8)));
	float corpo = step(abs(f.x), 0.34) * step(0.02, f.y);
	vec3 roupa = h2 < 0.25 ? vec3(0.9, 0.12, 0.1) : (h2 < 0.45 ? vec3(0.98, 0.8, 0.1) : (h2 < 0.65 ? vec3(0.1, 0.35, 0.95) : (h2 < 0.85 ? vec3(0.95) : vec3(0.1, 0.7, 0.3))));
	vec3 c = vec3(0.10, 0.12, 0.18);
	if (h > 0.10) { c = mix(c, roupa, corpo); c = mix(c, mix(vec3(0.9, 0.68, 0.5), vec3(0.35, 0.2, 0.12), fract(h * 9.0)), cab); }
	ALBEDO = c; ROUGHNESS = 1.0;
}
