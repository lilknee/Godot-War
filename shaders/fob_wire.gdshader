







shader_type spatial;
render_mode cull_disabled;



uniform float metal : hint_range(0.0, 1.0) = 0.12;
uniform float rough : hint_range(0.0, 1.0) = 0.86;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float frost : hint_range(0.0, 1.0) = 0.0;
uniform vec3 frost_tint : source_color = vec3(0.78, 0.81, 0.86);

varying vec3 world_nrm;

void vertex() {
	world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}

	float lying = frost * smoothstep(0.2, 0.9, normalize(world_nrm).y * (FRONT_FACING ? 1.0 : -1.0));
	ALBEDO = mix(COLOR.rgb * tint, frost_tint, lying);
	METALLIC = metal * (1.0 - lying);
	ROUGHNESS = mix(rough, 0.7, lying);
	SPECULAR = 0.4;
}
