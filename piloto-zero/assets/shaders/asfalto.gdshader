shader_type spatial;
// UV.x = metros a partir do centro; UV.y = metros ao longo; UV2.x = posição da linha de corrida
uniform vec3 base : source_color = vec3(0.17, 0.175, 0.19);
uniform float comprimento = 2000.0;
uniform float molhado = 0.0;
uniform float neon = 0.0;
uniform float neve = 0.0;
uniform vec3 cor_neon : source_color = vec3(0.1, 0.9, 1.0);
uniform float portao1 = 0.0; uniform float portao2 = 0.0; uniform float portao3 = 0.0;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
void fragment() {
	float x = UV.x; float s = UV.y;
	float g = texture(ruido, vec2(x, s) * 0.9).r;
	float g2 = texture(ruido, vec2(x * 0.03, s * 0.006)).r;
	vec3 c = base * (0.84 + 0.26 * g + 0.14 * g2);
	float bl = exp(-pow((x - UV2.x) / 1.7, 2.0));
	c *= 1.0 - bl * 0.30;                       // borracha na linha ideal
	c *= 1.0 - 0.10 * step(0.97, fract(s / 46.0)); // emendas
	float ax = abs(x);
	float aa = fwidth(ax) + 0.01;
	float faixa = smoothstep(aa, 0.0, abs(ax - 6.55) - 0.10);
	float lin = faixa * (0.86 + 0.14 * g);
	// largada quadriculada
	float sl = min(s, comprimento - s);
	if (sl < 1.4 && ax < 6.5) {
		float q = mod(floor((x + 20.0) / 0.7) + floor((s < 10.0 ? s : s - comprimento + 1.4) / 0.7), 2.0);
		c = mix(c, vec3(q > 0.5 ? 0.92 : 0.03), 0.95);
	}
	// colchetes do grid
	float r = comprimento - s;
	if (r < 72.0 && r > 4.0) {
		float i = floor((r - 3.6) / 8.0);
		float lado = mod(i, 2.0) < 0.5 ? -3.0 : 3.0;
		float z = r - 3.6 - i * 8.0; float dx = abs(x - lado);
		lin = max(lin, step(dx, 1.25) * step(z, 0.18));
		lin = max(lin, step(abs(dx - 1.2), 0.07) * step(z, 1.6));
	}
	c = mix(c, vec3(0.90, 0.91, 0.93), lin * (1.0 - neon * 0.4));
	vec3 e = vec3(0.0);
	// portões: faixa luminosa no chão
	for (int k = 0; k < 3; k++) {
		float p = k == 0 ? portao1 : (k == 1 ? portao2 : portao3);
		float dz = s - p;
		if (dz > -9.0 && dz < 0.5) {
			float ch = step(0.5, fract((dz + ax * 0.55) / 3.0));
			e += vec3(0.62, 0.95, 0.12) * (ch * 0.55 * smoothstep(-9.0, 0.0, dz) + step(-0.5, dz) * 1.2) * step(ax, 6.4);
		}
	}
	c = mix(c, vec3(0.80, 0.86, 0.93), neve * smoothstep(4.2, 6.6, ax + g2 * 1.6) * 0.75);
	float poca = smoothstep(0.42, 0.62, texture(ruido, vec2(x * 0.045, s * 0.022)).r) * molhado;
	c *= 1.0 - 0.42 * molhado;
	ALBEDO = c;
	ROUGHNESS = mix(0.92 - bl * 0.12, mix(0.36, 0.05, poca), molhado);
	SPECULAR = mix(0.25, 0.75, molhado);
	e += neon * cor_neon * smoothstep(0.35, 0.0, abs(ax - 6.75)) * 1.6;
	EMISSION = e;
}
