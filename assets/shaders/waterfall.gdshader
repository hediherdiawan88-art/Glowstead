shader_type spatial;
render_mode cull_disabled;

// Falling water: vertical streaks scrolling downward, white highlights and soft edges.
varying vec3 wpos;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float streak = vnoise(vec2(wpos.x * 5.0, wpos.y * 1.2 + TIME * 5.5));
	float streak2 = vnoise(vec2(wpos.x * 11.0 + 3.0, wpos.y * 2.4 + TIME * 8.0));
	float w = clamp(streak * 0.6 + streak2 * 0.5, 0.0, 1.0);
	vec3 col = mix(vec3(0.30, 0.65, 0.75), vec3(0.95, 0.99, 1.0), smoothstep(0.45, 0.9, w));
	ALBEDO = col;
	ROUGHNESS = 0.2;
	EMISSION = col * 0.18;
	ALPHA = clamp(0.55 + w * 0.4, 0.0, 0.95);
}
