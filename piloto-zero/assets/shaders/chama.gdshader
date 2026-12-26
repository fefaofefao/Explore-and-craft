shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 cor : source_color = vec4(0.3, 0.7, 1.0, 1.0);
void fragment() {
	float t = UV.y; float n = sin(TIME * 46.0 + UV.x * 25.0) * 0.12;
	float a = smoothstep(1.0, 0.0, t + n);
	ALBEDO = mix(cor.rgb, vec3(1.0), smoothstep(0.45, 0.0, t)); ALPHA = a * a * cor.a;
}
