shader_type spatial;
uniform vec3 anel : source_color = vec3(1.0, 0.3, 0.3);
uniform vec3 aro : source_color = vec3(0.7);
uniform float giro = 0.0;   // 0 parado .. 1 borrado
varying vec3 lp;
varying flat int parte;
void vertex() { lp = VERTEX; parte = int(COLOR.r * 16.0 + 0.5); }
void fragment() {
	vec3 a = vec3(0.028, 0.03, 0.036); float r = 0.85; float m = 0.0;
	if (parte == 1) { a = anel; r = 0.7; }
	else if (parte == 2) {
		float raio = length(lp.yz);
		float an = atan(lp.y, lp.z);
		float br = smoothstep(0.25, 0.35, abs(sin(an * 2.5)));
		br = mix(br, 0.65, giro);
		a = mix(aro, vec3(0.04, 0.045, 0.06), br * step(0.07, raio) * step(raio, 0.20));
		r = 0.3; m = 0.55;
	}
	ALBEDO = a; ROUGHNESS = r; METALLIC = 0.0; SPECULAR = 0.1;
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
