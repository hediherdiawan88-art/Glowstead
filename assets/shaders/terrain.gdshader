shader_type spatial;
render_mode specular_schlick_ggx;

// Natural-looking ground: vertex COLOR = regional base tint (alpha = shore wetness),
// procedural multi-scale noise for patchy grass / soil, rock on steep slopes and
// perturbed normals for fine relief.
uniform float rock_amount = 1.0;
uniform vec3 rock_a : source_color = vec3(0.36, 0.35, 0.33);
uniform vec3 rock_b : source_color = vec3(0.56, 0.54, 0.50);

varying vec3 wpos;
varying vec3 wnorm;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		s += a * vnoise(p);
		p = p * 2.03 + vec2(7.1, 3.7);
		a *= 0.5;
	}
	return s;
}

void vertex() {
	wpos = VERTEX;
	wnorm = NORMAL;
}

void fragment() {
	vec2 p = wpos.xz;
	float n1 = fbm(p * 0.45);
	float n2 = fbm(p * 2.3 + 13.7);
	float n3 = vnoise(p * 24.0);
	float blades = vnoise(vec2(p.x * 38.0, p.y * 9.0));

	vec3 col = COLOR.rgb * (0.70 + 0.62 * n1);
	col *= 0.88 + 0.24 * n2;
	col += (n3 - 0.5) * 0.05 + (blades - 0.5) * 0.04;
	// subtle warm / cool patches so large areas do not look flat
	col = mix(col, col * vec3(1.14, 1.05, 0.80), smoothstep(0.55, 0.8, n1) * 0.5);

	float slope = 1.0 - clamp(normalize(wnorm).y, 0.0, 1.0);
	float rockmask = smoothstep(0.20, 0.42, slope + (n2 - 0.5) * 0.16) * rock_amount;
	vec3 rock = mix(rock_a, rock_b, n2) * (0.75 + 0.5 * fbm(p * 3.1 + wpos.y * 1.7));
	col = mix(col, rock, clamp(rockmask, 0.0, 1.0));

	float wet = COLOR.a;
	col *= mix(1.0, 0.60, wet);
	ALBEDO = col;
	ROUGHNESS = mix(0.96, 0.5, wet);
	SPECULAR = mix(0.25, 0.6, wet);

	float e = 0.12;
	float g0 = fbm(p * 5.0);
	float gx = fbm((p + vec2(e, 0.0)) * 5.0);
	float gz = fbm((p + vec2(0.0, e)) * 5.0);
	vec3 pert = vec3(-(gx - g0), 0.0, -(gz - g0)) * (1.1 + rockmask * 1.5);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(pert, 0.0)).xyz);
}
