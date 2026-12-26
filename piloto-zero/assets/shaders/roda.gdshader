shader_type spatial;
// Partes: 0 borracha, 1 faixa, 2 aro, 3 fundo do aro, 4 porca. Verde do vértice = sombra gravada.
uniform vec3 anel : source_color = vec3(1.0, 0.3, 0.3);
uniform vec3 aro : source_color = vec3(0.7);
uniform float reflexo = 1.0;
uniform float giro = 0.0;   // 0 parado .. 1 borrado
uniform sampler2D letras : filter_linear_mipmap, repeat_enable;
varying vec3 lp;
varying vec3 ln;
varying flat int parte;
varying float oclui;
void vertex() { lp = VERTEX; ln = NORMAL; parte = int(COLOR.r * 16.0 + 0.5); oclui = COLOR.g; }
void fragment() {
	float raio = length(lp.yz);
	vec3 a = vec3(0.135, 0.124, 0.170); float brilha = 0.05; vec3 e = vec3(0.0);
	if (parte == 0) {
		if (abs(ln.x) > 0.45) { // lateral: letras e faixa na cor do composto
			float an = atan(lp.y, lp.z) / 6.28318 * (lp.x > 0.0 ? -1.0 : 1.0);
			float v = 1.0 - (raio - 0.279) / 0.046;
			float k = 0.0;
			if (v > 0.0 && v < 1.0) k = mix(texture(letras, vec2(an * 2.0, v)).r, 0.45, giro);
			k = max(k, smoothstep(0.0035, 0.0015, abs(raio - 0.3375)) );
			a = mix(a, anel, k); a *= 1.0 - 0.35 * smoothstep(0.004, 0.0, abs(raio - 0.270));
		} else a = mix(a, vec3(0.215, 0.200, 0.250), 0.8 * smoothstep(0.02, 0.0, abs(lp.x) - 0.10)); // banda polida pelo asfalto
	}
	else if (parte == 1) a = anel;
	else if (parte == 2) { a = mix(aro, vec3(0.80, 0.82, 0.90), 0.25); brilha = 0.8; }
	else if (parte == 3) { a = mix(vec3(0.045, 0.040, 0.065), aro * 0.45, giro * 0.7); }
	else if (parte == 4) { a = anel; brilha = 0.8; }
	vec3 rf = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	vec3 amb = mix(vec3(0.10, 0.08, 0.16), vec3(0.86, 0.90, 1.0), smoothstep(-0.05, 0.25, rf.y));
	ALBEDO = a * mix(0.45, 1.0, oclui);
	EMISSION = a * oclui * max(reflexo - 1.0, 0.0) * 0.45 + amb * (brilha * (0.10 + 0.4 * f) + 0.045 * f) * oclui;
	ROUGHNESS = parte == 0 ? 0.8 : 0.2; METALLIC = 0.0; SPECULAR = 0.0;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float t = 0.44 + 0.34 * smoothstep(-0.25, 0.75, n) * mix(0.55, 1.0, ATTENUATION) + 0.34 * smoothstep(0.05, 0.25, n) * ATTENUATION;
	if (!LIGHT_IS_DIRECTIONAL) t = smoothstep(0.0, 0.6, n) * 0.6 * ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR * t / PI;
	float h = max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0);
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * (pow(h, 24.0) * 0.05 + (ROUGHNESS < 0.5 ? smoothstep(0.990, 0.996, h) * 0.7 : 0.0));
}
