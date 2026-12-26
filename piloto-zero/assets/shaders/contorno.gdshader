shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
// Casca escura em volta do modelo: engrossa com a distância para o traço não sumir.
uniform float larg = 0.0035;
uniform vec3 cor : source_color = vec3(0.10, 0.06, 0.18);
void vertex() {
	float d = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	VERTEX += NORMAL * clamp(larg * d, 0.010, 0.075);
}
void fragment() { ALBEDO = cor; }
