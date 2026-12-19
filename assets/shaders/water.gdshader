shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

// Realistic flowing water: depth-tinted (vertex COLOR.r = depth 0..1), animated normals,
// sky reflection (fresnel), sun glints, shoreline foam and drifting foam streaks.
uniform vec3 shallow_color : source_color = vec3(0.16, 0.52, 0.50);
uniform vec3 deep_color : source_color = vec3(0.015, 0.14, 0.21);
uniform vec3 sky_color : source_color = vec3(0.62, 0.78, 0.92);
uniform float flow_speed = 0.55;
uniform float ripple_strength = 0.30;
uniform float depth_mul = 1.0;
uniform float flow_dir = 1.0;

varying vec3 wpos;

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
	for (int i = 0; i < 3; i++) {
		s += a * vnoise(p);
		p = p * 2.03 + vec2(5.2, 1.3);
		a *= 0.5;
	}
	return s;
}

float surf(vec2 p, float t) {
	float f = t * flow_speed * flow_dir;
	float h = fbm(vec2(p.x * 1.4, p.y * 0.8 - f)) * 0.6;
	h += fbm(vec2(p.x * 3.1 + t * 0.07, p.y * 2.4 - f * 1.7)) * 0.4;
	return h;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += (surf(wpos.xz, TIME) - 0.4) * 0.05;
}

void fragment() {
	float e = 0.07;
	float h0 = surf(wpos.xz, TIME);
	float hx = surf(wpos.xz + vec2(e, 0.0), TIME);
	float hz = surf(wpos.xz + vec2(0.0, e), TIME);
	vec3 nw = normalize(vec3((h0 - hx) / e * ripple_strength, 1.0, (h0 - hz) / e * ripple_strength));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);

	float depth = clamp(COLOR.r * depth_mul, 0.0, 1.0);
	vec3 col = mix(shallow_color, deep_color, smoothstep(0.0, 0.85, depth));
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	col = mix(col, sky_color, clamp(fres * 0.75, 0.0, 0.8));

	// shoreline foam with animated breakup, plus faint foam streaks carried by the current
	float breakup = fbm(wpos.xz * 3.0 + vec2(0.0, -TIME * 0.4));
	float shore = smoothstep(0.16, 0.0, depth + (breakup - 0.5) * 0.14);
	float streak = smoothstep(0.80, 0.95, h0) * 0.35;
	float foam = clamp(shore + streak, 0.0, 1.0);
	col = mix(col, vec3(0.93, 0.97, 0.98), foam * 0.85);

	ALBEDO = col;
	ROUGHNESS = mix(0.06, 0.4, foam);
	SPECULAR = 0.75;
	METALLIC = 0.0;
	EMISSION = col * 0.07;
	ALPHA = clamp(mix(0.55, 0.93, smoothstep(0.0, 0.45, depth)) + foam * 0.3, 0.0, 1.0);
}
