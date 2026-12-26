shader_type spatial;
uniform float noite = 0.0;
uniform vec3 vidro : source_color = vec3(0.30, 0.48, 0.66);
varying vec3 lp; varying vec3 ln; varying float id; varying vec3 tam; varying vec3 cor;
void vertex() {
	tam = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	lp = VERTEX * tam; ln = NORMAL; id = INSTANCE_CUSTOM.r; cor = COLOR.rgb;
}
void fragment() {
	vec3 c = cor; vec3 e = vec3(0.0); float r = 0.85; float m = 0.0;
	if (abs(ln.y) < 0.5) {
		vec2 q = vec2(abs(ln.x) > 0.5 ? lp.z : lp.x, lp.y) / vec2(3.2, 3.6);
		vec2 f = fract(q); vec2 i = floor(q);
		float jan = step(0.16, f.x) * step(f.x, 0.84) * step(0.22, f.y) * step(f.y, 0.80);
		if (id > 0.6) jan = step(0.05, f.x) * step(0.10, f.y);
		float h = fract(sin(dot(i, vec2(12.98, 78.23)) + id * 91.0 + ln.x * 7.0 + ln.z * 3.0) * 43758.5);
		c = mix(c, vidro * (0.7 + 0.5 * h), jan); r = mix(r, 0.12, jan); m = jan * 0.35;
		e = jan * noite * step(0.55, h) * mix(vec3(1.0, 0.75, 0.40), h > 0.85 ? vec3(0.3, 0.8, 1.0) : vec3(1.0, 0.85, 0.6), 0.6) * 1.3;
		if (noite > 0.5 && id > 0.45 && f.x > 0.0) {
			float borda = step(tam.x * 0.5 - 0.45, abs(lp.x)) * step(tam.z * 0.5 - 0.45, abs(lp.z));
			e += borda * (id > 0.72 ? vec3(1.0, 0.15, 0.6) : vec3(0.1, 0.8, 1.0)) * 2.2;
		}
	} else { c *= 0.75; }
	ALBEDO = c; ROUGHNESS = r; METALLIC = m; EMISSION = e;
}
