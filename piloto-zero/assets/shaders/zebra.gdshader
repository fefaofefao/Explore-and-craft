shader_type spatial;
uniform vec3 a : source_color = vec3(0.85, 0.08, 0.08); uniform vec3 b : source_color = vec3(0.95);
void fragment() { ALBEDO = mix(a, b, step(0.5, fract(UV.y / 4.0))); ROUGHNESS = 0.7; }
