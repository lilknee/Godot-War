



shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_disabled;

uniform float open = 1.0;
uniform float flare = 0.0;
uniform float lying = 0.0;
uniform float half_chord = 2.39;
uniform float top = 7.13;
uniform vec3 col : source_color = vec3(0.13, 0.13, 0.12);

void vertex() {
	vec3 p = VERTEX;
	float up = clamp(UV2.x / max(top - 2.0, 0.5), 0.0, 1.0);
	float o = smoothstep(0.0, 0.85, open);
	p.x *= mix(1.0, mix(0.07, 1.0, o), up);
	p.z *= mix(1.0, mix(0.32, 1.0, o), up);
	p.y -= flare * smoothstep(-0.2, 1.0, VERTEX.z / half_chord) * 1.15 * up;
	VERTEX = p;
}

void fragment() {
	if (lying > 0.35) {
		discard;
	}
	ALBEDO = col;
	ROUGHNESS = 0.9;
}
