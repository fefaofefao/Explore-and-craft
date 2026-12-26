shader_type spatial;
// Um único material por carro: o canal vermelho do vértice diz qual é a parte.
uniform vec3 c1 : source_color = vec3(0.9, 0.1, 0.08);
uniform vec3 c2 : source_color = vec3(1.0);
uniform vec3 c3 : source_color = vec3(0.8, 1.0, 0.2);
uniform vec3 c_asa_t : source_color = vec3(1.0);
uniform vec3 c_asa_d : source_color = vec3(1.0);
uniform vec3 c_motor : source_color = vec3(1.0);
uniform vec3 c_lado : source_color = vec3(1.0);
uniform int padrao = 1;
uniform vec4 brilho : source_color = vec4(0.0);
uniform float freio = 0.0;
uniform float realce = 0.0;
varying vec3 lp;
varying flat int parte;
void vertex() { lp = VERTEX; parte = int(COLOR.r * 16.0 + 0.5); }
vec3 pintura(vec3 p) {
	float ax = abs(p.x);
	if (padrao == 1) {
		vec3 c = mix(c1, c2, smoothstep(0.012, 0.0, ax - 0.10 - max(0.0, p.z) * 0.02));
		c = mix(c, c3, smoothstep(0.012, 0.0, abs(ax - 0.145) - 0.018));
		return mix(c, c2, step(p.y, 0.24));
	}
	if (padrao == 2) {
		float d = p.z * 0.55 + p.y * 1.3 - 0.75;
		vec3 c = mix(c1, c2, smoothstep(0.0, 0.015, d));
		return mix(c, c3, smoothstep(0.015, 0.0, abs(d + 0.05) - 0.03));
	}
	if (padrao == 3) {
		vec3 c = mix(c1, c2, smoothstep(-1.6, 1.9, p.z + sin(p.x * 6.0) * 0.1));
		return mix(c, c3, smoothstep(0.012, 0.0, abs(p.y - 0.40 - p.z * 0.05) - 0.02));
	}
	if (padrao == 4) {
		vec2 q = floor(vec2(p.z, p.y + p.x) * 7.0);
		float h = fract(sin(dot(q, vec2(12.98, 78.23))) * 43758.5);
		return mix(c1, h > 0.86 ? c3 : c2, step(1.0 - smoothstep(-2.0, 2.0, p.z) * 0.95, h));
	}
	float z = fract((p.z + ax * 0.9) * 1.6);
	vec3 c = mix(c1, c2, step(z, 0.13));
	return mix(c, c3, step(0.18, z) * step(z, 0.22));
}
void fragment() {
	vec3 a = vec3(0.045, 0.05, 0.065); float r = 0.42; float m = 0.25; vec3 e = vec3(0.0);
	if (parte == 1) { a = pintura(lp); r = 0.22; m = 0.08; }
	else if (parte == 2) { a = c_asa_t; r = 0.25; m = 0.12; e = c_asa_t * realce * 0.5; }
	else if (parte == 3) { a = c_asa_d; r = 0.25; m = 0.12; e = c_asa_d * realce * 0.5; }
	else if (parte == 4) { a = c_motor; r = 0.22; m = 0.35; e = c_motor * realce * 0.5; }
	else if (parte == 5) { a = c_lado; r = 0.25; m = 0.12; e = c_lado * realce * 0.5; }
	else if (parte == 6) { a = c2; r = 0.18; m = 0.0; }              // capacete
	else if (parte == 7) { a = vec3(0.02, 0.025, 0.05); r = 0.05; m = 0.9; } // viseira
	else if (parte == 8) { a = vec3(0.62, 0.66, 0.74); r = 0.3; m = 0.8; }   // metal
	else if (parte == 9) { a = vec3(0.35, 0.02, 0.02); e = vec3(1.0, 0.06, 0.04) * (0.25 + freio * 3.0); }
	else if (parte == 10) { a = c3; r = 0.25; }
	ALBEDO = a; ROUGHNESS = r; METALLIC = 0.0; SPECULAR = 0.12;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	EMISSION = e + brilho.rgb * brilho.a * (0.15 + f * 1.6);
}
// Luz em dois tons, com um brilho recortado: traço de quadrinho.
void light() {
	float n = dot(NORMAL, LIGHT) * ATTENUATION;
	float t = mix(0.34, 1.0, smoothstep(0.10, 0.16, n)) + 0.18 * smoothstep(0.80, 0.84, n);
	if (!LIGHT_IS_DIRECTIONAL) t = smoothstep(0.15, 0.25, n) * 0.6;
	DIFFUSE_LIGHT += LIGHT_COLOR * t / PI;
	vec3 h = normalize(LIGHT + VIEW);
	SPECULAR_LIGHT += LIGHT_COLOR * step(0.985 - ROUGHNESS * 0.03, dot(NORMAL, h)) * ATTENUATION * (1.0 - ROUGHNESS) * 0.35;
}
