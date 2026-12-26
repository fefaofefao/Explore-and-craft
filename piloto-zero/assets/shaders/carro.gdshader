shader_type spatial;
// Um único material por carro: vermelho do vértice = parte, verde = sombra de contato gravada no modelo.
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
uniform float reflexo = 1.0;
uniform ivec2 numero = ivec2(-1, 0);          // dois algarismos; -1 esconde o primeiro
uniform sampler2D decalque : filter_linear_mipmap, repeat_disable;
varying vec3 lp;
varying vec3 ln;
varying flat int parte;
varying float oclui;
void vertex() { lp = VERTEX; ln = NORMAL; parte = int(COLOR.r * 16.0 + 0.5); oclui = COLOR.g; }
vec3 pintura(vec3 p) {
	float ax = abs(p.x);
	if (padrao == 1) { // faixa central que abre até o capô e base branca
		float w = 0.050 + 0.055 * smoothstep(-2.4, -0.9, p.z);
		vec3 c = mix(c1, c2, smoothstep(0.006, 0.0, ax - w) * step(0.30, p.y));
		c = mix(c, c3, smoothstep(0.006, 0.0, abs(ax - w - 0.028) - 0.012) * step(0.30, p.y));
		float s = p.y - 0.27 - (p.z + 0.4) * 0.07;
		if (ax > 0.30 && p.z > -0.6) { c = mix(c, c2, smoothstep(0.006, 0.0, s)); c = mix(c, c3, smoothstep(0.006, 0.0, abs(s - 0.018) - 0.010)); }
		return c;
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
float algarismo(vec2 u, int n) {
	if (n < 0 || u.x < 0.0 || u.x > 1.0 || u.y < 0.0 || u.y > 1.0) return 0.0;
	return texture(decalque, vec2((float(n) + 0.02 + u.x * 0.96) * 102.0 / 1024.0, u.y * 0.5)).r;
}
float dupla(vec2 u) { // u: -1..1 na largura, 0..1 na altura
	if (numero.x < 0) return algarismo(vec2(u.x + 0.5, u.y), numero.y);
	return max(algarismo(vec2(u.x + 1.0, u.y), numero.x), algarismo(vec2(u.x, u.y), numero.y));
}
void fragment() {
	vec3 tinta = vec3(0.012, 0.006, 0.03);
	vec3 a = vec3(0.150, 0.138, 0.200); float verniz = 0.30; float r = 0.5; vec3 e = vec3(0.0);
	vec3 n = normalize(ln);
	if (parte == 1) {
		a = pintura(lp); verniz = 1.0; r = 0.12;
		if (n.y > 0.45 && lp.z < -0.78 && lp.z > -1.20) { // número no bico
			vec2 q = vec2(lp.x, lp.z + 0.99); float rr = length(q * vec2(1.0, 0.86));
			a = mix(a, tinta, smoothstep(0.004, 0.0, rr - 0.163)); a = mix(a, vec3(1.0, 0.95, 0.88), smoothstep(0.004, 0.0, rr - 0.148));
			a = mix(a, tinta, dupla(vec2(-q.x / 0.105, (0.115 - q.y) / 0.23)));
		}
		if (abs(n.x) > 0.5 && abs(lp.x) > 0.3 && lp.z > -0.32 && lp.z < 0.62) { // nome na lateral
			vec2 u = vec2((lp.z + 0.30) / 0.72, 1.0 - (lp.y - 0.415) / 0.17); if (lp.x < 0.0) {} else u.x = 1.0 - u.x;
			if (u.x > 0.0 && u.x < 1.0 && u.y > 0.0 && u.y < 1.0) {
				float k = numero.x < 0 ? texture(decalque, vec2(u.x * 0.5, 0.5 + u.y * 0.5)).r : dupla(vec2((u.x - 0.5) * 4.4, u.y));
				a = mix(a, dot(c1, vec3(0.3, 0.6, 0.1)) > 0.45 ? tinta : vec3(1.0, 0.95, 0.88), k);
			}
		}
	}
	else if (parte == 2) { a = c_asa_t; verniz = 0.9; r = 0.15; e = c_asa_t * realce * 0.3; }
	else if (parte == 3) { a = c_asa_d; verniz = 0.9; r = 0.15; e = c_asa_d * realce * 0.3; }
	else if (parte == 4) { a = c_motor; verniz = 0.9; r = 0.12; e = c_motor * realce * 0.3; }
	else if (parte == 5) { a = c_lado; verniz = 0.9; r = 0.15; e = c_lado * realce * 0.3; }
	else if (parte == 6) { // capacete: base clara, faixa e gomo na cor do carro
		float ax = abs(lp.x); a = mix(c2, c1, smoothstep(0.002, 0.0, ax - 0.060)); a = mix(a, c3, smoothstep(0.002, 0.0, abs(ax - 0.070) - 0.010)); verniz = 1.0; r = 0.10; }
	else if (parte == 7) { a = mix(vec3(0.10, 0.03, 0.30), vec3(0.02, 0.75, 0.80), smoothstep(0.85, 0.97, lp.y + lp.x * 0.15)); verniz = 2.2; r = 0.04; }
	else if (parte == 8) { a = vec3(0.50, 0.52, 0.60); verniz = 1.3; r = 0.2; }
	else if (parte == 9) { a = vec3(0.45, 0.02, 0.03); e = vec3(1.0, 0.06, 0.04) * (0.30 + freio * 3.0); }
	else if (parte == 10) { a = c3; verniz = 0.8; r = 0.15; }
	else if (parte == 11) { a = mix(c1, vec3(1.0), 0.15); }
	// verniz: céu claro em cima, horizonte e chão escuro refletidos
	vec3 rf = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 ceu = mix(vec3(0.62, 0.72, 0.95), vec3(0.96, 0.97, 1.0), smoothstep(0.05, 0.75, rf.y));
	vec3 amb = mix(vec3(0.10, 0.08, 0.16), ceu, smoothstep(-0.04, 0.10, rf.y));
	float lamp = smoothstep(0.80, 0.86, rf.y) * smoothstep(0.42, 0.34, abs(rf.x));
	float forca = verniz * (0.075 + 0.55 * f) * mix(0.25, 1.0, oclui) * reflexo;
	float oc = mix(0.38, 1.0, oclui);
	ALBEDO = a * oc * mix(vec3(0.86, 0.80, 1.0), vec3(1.0), oclui) * (1.0 - min(forca, 0.6));
	ROUGHNESS = r; METALLIC = 0.0; SPECULAR = 0.0; AO = 1.0;
	EMISSION = a * oc * max(reflexo - 1.0, 0.0) * 0.45 + e + amb * forca * 0.62 + vec3(lamp * verniz * 0.16 * oclui * reflexo) + brilho.rgb * brilho.a * (0.15 + pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5) * 1.6);
}
// Volume suave com um degrau de luz e um brilho nítido de verniz.
void light() {
	float n = dot(NORMAL, LIGHT);
	float s = mix(0.55, 1.0, ATTENUATION);
	float t = 0.40 + 0.34 * smoothstep(-0.25, 0.75, n) * s + 0.34 * smoothstep(0.05, 0.22, n) * ATTENUATION;
	if (!LIGHT_IS_DIRECTIONAL) t = smoothstep(0.0, 0.6, n) * 0.6 * ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR * t / PI;
	float h = max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0);
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * (smoothstep(0.9965, 0.9985, h) * 0.9 + pow(h, 60.0) * 0.16) * smoothstep(0.5, 0.1, ROUGHNESS);
}
