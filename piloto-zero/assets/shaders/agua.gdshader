shader_type spatial;
uniform vec3 cor : source_color; uniform vec3 raso : source_color;
uniform float lava = 0.0;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = texture(ruido, w.xz * 0.012 + TIME * 0.012).r + texture(ruido, w.zx * 0.021 - TIME * 0.016).r;
	ALBEDO = mix(cor, raso, smoothstep(0.7, 1.35, n)); 
	ROUGHNESS = 0.12; SPECULAR = 0.7;
	EMISSION = vec3(1.0) * smoothstep(1.34, 1.42, n) * 0.35 + ALBEDO * lava * (0.5 + 0.5 * smoothstep(0.8, 1.3, n));
}
