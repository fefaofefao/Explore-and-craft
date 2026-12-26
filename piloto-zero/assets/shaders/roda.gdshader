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
	ALBEDO = a; ROUGHNESS = r; METALLIC = m;
}
