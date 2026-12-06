

shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D field : filter_linear, repeat_disable;

uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 1.0;

uniform vec3 dead_col : source_color = vec3(0.015, 0.13, 0.27);
uniform vec3 warm_col : source_color = vec3(0.55, 0.20, 0.02);
uniform vec3 hot_col : source_color = vec3(0.48, 0.03, 0.02);
uniform float dead_alpha : hint_range(0.0, 1.0) = 0.44;
uniform float warm_alpha : hint_range(0.0, 1.0) = 0.50;
uniform float contours : hint_range(1.0, 12.0) = 5.0;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = (world.xz - rect.xy) / rect.zw;
	float v = texture(field, uv).r;
	vec3 c = mix(dead_col, warm_col, smoothstep(0.03, 0.34, v));
	c = mix(c, hot_col, smoothstep(0.42, 0.95, v));
	float a = mix(dead_alpha, warm_alpha, smoothstep(0.03, 0.34, v));

	float s = v * contours;
	float w = max(fwidth(s), 0.0001);
	float line = 1.0 - clamp(abs(fract(s - 0.5) - 0.5) / w, 0.0, 1.0);

	float e = max(fwidth(v), 0.0001);
	float edge = 1.0 - clamp(abs(v - 0.05) / (e * 1.5), 0.0, 1.0);
	ALBEDO = c + vec3(line * 0.10 + edge * 0.24);
	ALPHA = clamp((a + line * 0.14 + edge * 0.3) * strength, 0.0, 1.0);
}
