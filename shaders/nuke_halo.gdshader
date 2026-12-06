shader_type spatial;






render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled,
		shadows_disabled, fog_disabled;

uniform vec3 color = vec3(1.0, 0.95, 0.85);
uniform float energy = 1.0;

uniform float spread = 1.0;


void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r2 = dot(d, d);
	float core = exp(-r2 * 18.0);
	float skirt = exp(-r2 * mix(9.0, 3.2, clamp(spread, 0.0, 1.0)));
	float g = core * 0.55 + skirt * 0.45;
	g *= 1.0 - smoothstep(0.82, 1.0, r2);
	ALBEDO = color * energy * g;
	ALPHA = 1.0;
}
