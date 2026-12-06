






shader_type spatial;
render_mode cull_back;

uniform float metal : hint_range(0.0, 1.0) = 0.45;
uniform float rough : hint_range(0.0, 1.0) = 0.56;
uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.82, 0.85, 0.90);

uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);

varying vec3 world_nrm;

void vertex() {
	world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float lying = snow * 0.8 * smoothstep(0.55, 0.9, normalize(world_nrm).y);
	ALBEDO = mix(COLOR.rgb * tint, snow_tint, lying);
	METALLIC = metal * (1.0 - lying);
	ROUGHNESS = mix(rough, 0.62, lying);
	SPECULAR = 0.4;
}
