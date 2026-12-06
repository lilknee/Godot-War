












shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;


uniform float backlit : hint_range(0.0, 1.0) = 0.5;

varying float kind;

void vertex() {
	kind = COLOR.a;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float inside;
	if (kind < 0.5) {
		float w = (1.0 - q.y * q.y) * (0.6 + 0.14 * q.y);
		inside = step(abs(q.x), w);
	} else {
		inside = step(dot(q, q), 0.85);
	}
	ALPHA = inside;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = COLOR.rgb;
	ROUGHNESS = kind < 0.5 ? 0.6 : 0.85;
	SPECULAR = 0.35;
	BACKLIGHT = kind < 0.5 ? COLOR.rgb * backlit : vec3(0.0);
}
