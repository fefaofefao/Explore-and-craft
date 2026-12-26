shader_type sky;
uniform vec3 topo : source_color;
uniform vec3 meio : source_color;
uniform vec3 horizonte : source_color;
uniform vec3 cor_nuvem : source_color;
uniform vec3 sombra_nuvem : source_color;
uniform float cobertura = 0.45;
uniform float estrelas = 0.0;
uniform vec3 sol_dir = vec3(0.3, 0.4, -0.8);
uniform vec3 sol_cor : source_color = vec3(1.0, 0.9, 0.7);
uniform float passo = 11.0;
uniform sampler2D ruido : repeat_enable, filter_linear;
void sky() {
	vec3 d = EYEDIR;
	float h = max(d.y, 0.0);
	// faixas de cor com passagem em retícula, como impressão barata
	vec2 g = mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707)) * FRAGCOORD.xy / passo;
	float pt = 1.0 - length(fract(g) - 0.5) * 1.41;
	vec3 c = mix(horizonte, meio, smoothstep(-0.06, 0.06, h / 0.24 - pt));
	c = mix(c, topo, smoothstep(-0.06, 0.06, (h - 0.26) / 0.34 - pt));
	float s = max(dot(d, normalize(sol_dir)), 0.0);
	c += sol_cor * (step(0.985, s) * 0.10 + step(0.994, s) * 0.16 + smoothstep(0.9975, 0.9978, s) * 1.5);
	if (estrelas > 0.0) {
		vec2 q = d.xz / (d.y + 0.35) * 60.0;
		float r = fract(sin(dot(floor(q), vec2(12.9898, 78.233))) * 43758.5453);
		c += estrelas * step(0.985, r) * smoothstep(0.35, 0.0, length(fract(q) - 0.5)) * h;
	}
	if (d.y > 0.01) {
		vec2 u = d.xz / (d.y + 0.16) * 0.16;
		float n = texture(ruido, u).r * 0.65 + texture(ruido, u * 2.7 + 0.31).r * 0.35;
		float n2 = texture(ruido, u + normalize(sol_dir).xz * 0.025).r * 0.65 + texture(ruido, (u + normalize(sol_dir).xz * 0.025) * 2.7 + 0.31).r * 0.35;
		float m = smoothstep(1.0 - cobertura, 1.0 - cobertura + 0.018, n);
		float luz = smoothstep(-0.012, 0.0, n - n2 + 0.004);
		c = mix(c, mix(sombra_nuvem, cor_nuvem, luz), m * smoothstep(0.05, 0.08, d.y));
	}
	COLOR = c;
}
