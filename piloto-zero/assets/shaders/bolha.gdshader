shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;
uniform vec4 cor : source_color = vec4(0.3, 0.85, 1.0, 1.0);
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	vec2 q = vec2(atan(lp.x, lp.z) * 6.0, lp.y * 7.0); q.x += mod(floor(q.y), 2.0) * 0.5;
	float g = smoothstep(0.40, 0.49, max(abs(fract(q.x) - 0.5), abs(fract(q.y) - 0.5)));
	ALBEDO = cor.rgb; ALPHA = cor.a * (f * 0.9 + g * 0.22 * (0.6 + 0.4 * sin(TIME * 7.0 + lp.y * 9.0)) + 0.03);
}
