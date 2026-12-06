




shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_normal = false;
uniform float metal = 0.0;
uniform float rough = 1.0;
uniform vec2 uv_scale = vec2(1.0);

uniform sampler2D scratch_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float scratch = 0.0;
uniform float scratch_scale = 18.0;

varying vec3 tri_pos;
varying vec3 tri_nrm;

void vertex() {
	tri_pos = VERTEX * scratch_scale;
	tri_nrm = abs(NORMAL);
}

void fragment() {
	vec2 uv = UV * uv_scale;
	ALBEDO = texture(albedo_tex, uv).rgb * tint.rgb;
	vec3 orm = texture(orm_tex, uv).rgb;
	float r = orm.g * rough;
	if (scratch > 0.0) {
		vec3 w = tri_nrm / max(tri_nrm.x + tri_nrm.y + tri_nrm.z, 1e-4);
		float sc = texture(scratch_tex, tri_pos.yz).r * w.x + texture(scratch_tex, tri_pos.xz).r * w.y
			+ texture(scratch_tex, tri_pos.xy).r * w.z;
		r = mix(r, r * (0.55 + 0.9 * sc), scratch);
	}
	ROUGHNESS = clamp(r, 0.02, 1.0);
	METALLIC = orm.b * metal;
	AO = orm.r;
	AO_LIGHT_AFFECT = 0.25;
	if (has_normal) {
		NORMAL_MAP = texture(normal_tex, uv).rgb;
	}
}
