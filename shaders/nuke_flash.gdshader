shader_type canvas_item;



























render_mode blend_mix, unshaded;

uniform vec2 centre = vec2(0.5, 0.5);
uniform float aspect = 1.7778;
uniform float cover : hint_range(0.0, 1.0) = 0.0;
uniform float glare : hint_range(0.0, 1.0) = 0.0;
uniform float glare_r = 0.5;
uniform float halo : hint_range(0.0, 1.0) = 0.0;
uniform vec3 tint : source_color = vec3(1.0, 0.99, 0.96);
uniform vec3 halo_tint : source_color = vec3(1.0, 0.86, 0.66);


uniform float front = 100.0;
uniform float edge_cover : hint_range(0.0, 1.0) = 1.0;


uniform float glare_flat = 0.35;

void fragment() {
	vec2 d = (SCREEN_UV - centre) * vec2(aspect, 1.0);
	float rs = length(d);
	float r = rs / max(glare_r, 1e-3);

	float core = exp(-max(r - glare_flat, 0.0) * max(r - glare_flat, 0.0) * 2.2);

	float tail = 1.0 / (1.0 + r * r * 1.6);


	float rf = rs / max(front, 1e-3);
	float arrive = exp(-2.0 * rf * rf);
	float cov = cover * mix(1.0, edge_cover, smoothstep(0.0, 1.1, rs)) * arrive;
	float g = clamp(glare * core + halo * tail, 0.0, 1.0) * arrive;
	float a = clamp(cov + (1.0 - cov) * g, 0.0, 1.0);
	vec3 col = mix(halo_tint, tint, clamp(cov + glare * core, 0.0, 1.0));
	COLOR = vec4(col, a);
}
