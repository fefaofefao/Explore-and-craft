shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
// Holograma do carro fantasma: contorno aceso e listras que sobem.
uniform vec4 cor : source_color = vec4(0.45, 0.95, 1.0, 1.0);
uniform float forca = 1.0;
varying float alt;
void vertex() { alt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float l = smoothstep(0.35, 0.5, abs(fract(alt * 7.0 - TIME * 0.9) - 0.5));
	ALBEDO = mix(cor.rgb, vec3(1.0), f * 0.6);
	ALPHA = forca * clamp(0.16 + f * 0.75 + l * 0.16, 0.0, 0.92);
}
