shader_type spatial;
render_mode specular_disabled;
uniform float vento = 1.0;
varying float alt; varying float luz;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	alt = COLOR.a; luz = mix(0.66, 1.16, smoothstep(-0.7, 0.75, NORMAL.y)); // copa clara, miolo escuro
	float f = COLOR.a * vento;
	VERTEX.x += sin(TIME * 1.6 + o.x * 0.3 + VERTEX.y) * 0.10 * f;
	VERTEX.z += cos(TIME * 1.3 + o.z * 0.3) * 0.08 * f;
}
void fragment() { ALBEDO = COLOR.rgb * luz; ROUGHNESS = 0.95; EMISSION = COLOR.rgb * 0.06; }
