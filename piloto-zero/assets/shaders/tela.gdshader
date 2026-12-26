shader_type canvas_item;
// Efeitos de tela: linhas de velocidade, vinheta e fita rebobinando.
uniform sampler2D tela : hint_screen_texture, filter_linear;
uniform float vel = 0.0;
uniform float fita = 0.0;
uniform vec4 tinta : source_color = vec4(0.0);
uniform float prop = 0.45;
float h(float x) { return fract(sin(x * 91.7) * 43758.5); }
void fragment() {
	vec2 u = SCREEN_UV; vec4 o = vec4(0.0);
	vec2 c = (u - vec2(0.5, 0.60)); c.x *= prop; float d = length(c);
	if (vel > 0.0) {
		float a = atan(c.y, c.x) * 26.0; float i = floor(a); float t = floor(TIME * 24.0);
		float l = step(0.72, h(i + t * 0.37)) * smoothstep(0.5, 0.0, abs(fract(a) - 0.5)) ;
		o = vec4(1.0, 1.0, 1.0, l * smoothstep(0.17, 0.42, d) * vel * 0.55);
	}
	float v = smoothstep(0.24, 0.60, d);
	o = mix(o, vec4(tinta.rgb, 1.0), v * tinta.a);
	if (fita > 0.0) {
		float t = TIME;
		float b = step(0.92, h(floor(u.y * 38.0) + floor(t * 14.0)));
		float x = b * (h(floor(t * 20.0)) - 0.5) * 0.12 + sin(u.y * 90.0 + t * 40.0) * 0.0016;
		vec3 k; k.r = texture(tela, u + vec2(x + 0.007, 0.0)).r; k.g = texture(tela, u + vec2(x, 0.0)).g; k.b = texture(tela, u + vec2(x - 0.007, 0.0)).b;
		k = mix(vec3(dot(k, vec3(0.3, 0.6, 0.1))), k, 0.55) * vec3(0.80, 1.0, 1.12);
		k *= 0.86 + 0.14 * sin(u.y * 900.0); k += b * 0.10;
		o = vec4(k, fita);
	}
	COLOR = o;
}
