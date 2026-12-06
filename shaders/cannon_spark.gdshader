shader_type spatial;












render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform float core : hint_range(0.02, 1.0) = 0.38;
uniform float tail : hint_range(0.2, 8.0) = 1.9;

uniform vec3 col_cold = vec3(1.9, 0.42, 0.05);
uniform vec3 col_warm = vec3(3.4, 1.35, 0.16);
uniform vec3 col_hot  = vec3(6.0, 4.4, 1.9);
uniform float hot_end : hint_range(0.0, 1.0) = 0.16;
uniform float warm_end : hint_range(0.0, 1.0) = 0.85;
uniform float twinkle : hint_range(0.0, 1.0) = 0.38;
uniform float fade_in_last : hint_range(0.01, 1.0) = 0.28;

uniform float body : hint_range(0.0, 1.0) = 0.85;

uniform float glow : hint_range(0.0, 2.0) = 0.45;
uniform float min_px : hint_range(0.0, 8.0) = 2.0;
uniform float min_px_max : hint_range(1.0, 32.0) = 9.0;

#include "res://shaders/spark_streak.gdshaderinc"


void fragment() {
	float age = clamp(spark.x, 0.0, 1.0);
	float across = 1.0 - abs(UV.x * 2.0 - 1.0);
	float thread = pow(max(across, 0.0), 1.0 / max(core, 0.02));
	float sheath = pow(max(across, 0.0), 2.0);
	float along = pow(clamp(1.0 - UV.y, 0.0, 1.0), tail);
	float head = smoothstep(0.3, 0.0, UV.y) * across;
	float m = clamp(thread * along + head * 0.7, 0.0, 1.0);
	float halo = sheath * along * glow;

	vec3 tone = mix(col_hot, col_warm, smoothstep(0.0, max(hot_end, 1e-3), age));
	tone = mix(tone, col_cold, smoothstep(hot_end, max(warm_end, hot_end + 1e-3), age));
	float ph = spark.y * 91.7;
	float wink = 1.0 - twinkle * (0.5 - 0.5 * cos(TIME * spark.w + ph));
	float going = smoothstep(1.0, 1.0 - fade_in_last, age);
	float heat = clamp(spark.z, 0.0, 4.0);

	float k = m * wink * going;

	float cover = clamp(k * body * min(heat, 1.5) / 1.5, 0.0, 0.95);
	vec3 lit = tone * (0.55 + 0.45 * min(heat, 2.5));
	ALBEDO = lit * cover + tone * halo * wink * going * heat * 0.35;
	ALPHA = cover;
}
