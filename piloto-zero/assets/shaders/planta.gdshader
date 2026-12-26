shader_type spatial;
render_mode specular_disabled;
uniform float vento = 1.0;
varying float alt;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	alt = COLOR.a;
	float f = COLOR.a * vento;
	VERTEX.x += sin(TIME * 1.6 + o.x * 0.3 + VERTEX.y) * 0.10 * f;
	VERTEX.z += cos(TIME * 1.3 + o.z * 0.3) * 0.08 * f;
}
void fragment() { ALBEDO = COLOR.rgb; ROUGHNESS = 0.95; EMISSION = COLOR.rgb * 0.06; }
