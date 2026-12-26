shader_type spatial;
render_mode specular_disabled;
uniform vec3 a : source_color; uniform vec3 b : source_color; uniform vec3 rocha : source_color;
uniform float faixas = 0.0;
uniform float neve = 0.0;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
varying vec3 w; varying vec3 nw;
void vertex() { w = VERTEX; nw = NORMAL; }
void fragment() {
	float n = texture(ruido, w.xz * 0.006).r;
	float f = texture(ruido, w.xz * 0.055).r;
	vec3 c = mix(a, b, smoothstep(0.35, 0.65, n * 0.7 + f * 0.3));
	c *= 0.86 + 0.28 * f;
	// faixas de grama cortada perto da pista (UV.x = distância até a pista)
	c *= 1.0 + faixas * (step(0.5, fract(UV.y / 16.0)) - 0.5) * 0.16 * (1.0 - smoothstep(12.0, 26.0, UV.x));
	float inc = 1.0 - normalize(nw).y;
	c = mix(c, rocha * (0.8 + 0.4 * f), smoothstep(0.12, 0.30, inc));
	c = mix(c, vec3(0.92, 0.96, 1.0), neve * smoothstep(0.3, 0.1, inc) * 0.6);
	ALBEDO = c; ROUGHNESS = 0.95;
}
