shader_type spatial;






render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

uniform float roughness : hint_range(0.0, 1.0) = 0.84;
uniform float specular : hint_range(0.0, 1.0) = 0.30;

uniform float tint : hint_range(0.6, 1.4) = 1.0;

uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_colour : source_color = vec3(0.86, 0.88, 0.91);

uniform float snow_slope : hint_range(0.2, 1.0) = 0.62;

uniform float dust : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dust_colour : source_color = vec3(0.60, 0.52, 0.41);

uniform float foot_h : hint_range(0.0, 0.3) = 0.07;
uniform float foot_dark : hint_range(0.0, 1.0) = 0.35;

varying vec3 world_n;
varying float local_y;

void vertex() {
	world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	local_y = VERTEX.y;
}

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb * tint;
	float up = clamp((world_n.y - snow_slope) / max(1.0 - snow_slope, 0.05), 0.0, 1.0);
	c = mix(c, dust_colour, dust * (0.30 + 0.55 * up));
	float foot = 1.0 - smoothstep(0.0, max(foot_h, 0.001), local_y);
	c *= 1.0 - foot_dark * foot;
	float s = snow * up;
	c = mix(c, snow_colour, s);
	ALBEDO = c;
	ROUGHNESS = mix(roughness, 0.92, s);
	SPECULAR = mix(specular, 0.5, s);
}
