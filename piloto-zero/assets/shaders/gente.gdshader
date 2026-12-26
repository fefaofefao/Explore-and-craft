shader_type spatial;
render_mode specular_disabled;
// Torcedor: a cor do vértice diz o que é (roupa, pele ou cabelo); o dado da instância traz a roupa e um sorteio.
uniform float festa = 0.4;
varying vec3 cor;
void vertex() {
	float h = INSTANCE_CUSTOM.a; float t = TIME * (3.0 + h * 3.5) + h * 40.0;
	VERTEX.y += abs(sin(t)) * 0.30 * festa * step(0.25, fract(h * 7.0));
	VERTEX.x += sin(t * 0.5) * 0.10 * VERTEX.y;
	vec3 pele = mix(vec3(0.82, 0.48, 0.28), vec3(0.12, 0.05, 0.025), fract(h * 9.0));
	vec3 cabelo = mix(vec3(0.02, 0.012, 0.02), vec3(0.35, 0.14, 0.03), step(0.7, fract(h * 5.0)));
	cor = COLOR.a < 0.5 ? INSTANCE_CUSTOM.rgb : (COLOR.g > 0.5 ? cabelo : pele);
	cor *= mix(0.62, 1.08, smoothstep(-0.5, 0.8, NORMAL.y));
}
void fragment() { ALBEDO = cor; ROUGHNESS = 1.0; EMISSION = cor * 0.10; }
