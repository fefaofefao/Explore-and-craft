shader_type spatial;
render_mode cull_disabled;
uniform vec3 cor : source_color = vec3(0.75); uniform vec3 p1 : source_color; uniform vec3 p2 : source_color;
uniform float neon = 0.0;
void fragment() {
	float y = UV.x; float s = UV.y;
	float bl = floor(s / 14.0);
	float h = fract(sin(bl * 12.9898) * 43758.5);
	vec3 c = cor * (0.85 + 0.15 * y);
	if (h > 0.55 && y > 0.16 && y < 0.86) {
		float u = fract(s / 14.0);
		vec3 k = h > 0.78 ? p1 : p2;
		float diag = step(0.5, fract((u * 14.0 + y * 1.2) / 2.8));
		c = (u < 0.30 || u > 0.70) ? mix(k, k * 0.62, diag) : k;
		c = mix(c, vec3(1.0), step(abs(y - 0.51), 0.10) * step(abs(u - 0.5), 0.14));
	}
	c *= 1.0 - 0.5 * step(0.985, fract(s / 3.5));
	ALBEDO = c; ROUGHNESS = 0.7;
	EMISSION = neon * mix(p1, p2, step(0.5, fract(s / 40.0))) * step(0.90, y) * 1.8;
}
