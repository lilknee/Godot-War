











uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float roughness : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D texture_roughness : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 roughness_channel = vec4(1.0, 0.0, 0.0, 0.0);
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform float specular : hint_range(0.0, 1.0) = 0.5;
uniform sampler2D texture_normal : hint_roughness_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float normal_scale = 1.0;
uniform bool normal_on = false;
uniform sampler2D texture_ao : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 ao_channel = vec4(1.0, 0.0, 0.0, 0.0);
uniform float ao_light_affect = 0.0;
uniform bool ao_on = false;
uniform bool triplanar = false;
uniform bool world_triplanar = false;
uniform float uv1_blend_sharpness = 1.0;
uniform vec3 uv1_scale = vec3(1.0);
uniform vec3 uv1_offset = vec3(0.0);
uniform bool vertex_albedo = false;
uniform bool vertex_srgb = false;

uniform vec3 cap_col : source_color = vec3(0.10, 0.10, 0.10);

uniform float cap_band = 0.7;


uniform float cut_y = 1.0e6;


uniform float cut_soft = 0.0;

varying vec3 w_pos;
varying vec3 uv1_triplanar_pos;
varying vec3 uv1_power_normal;

vec4 triplanar_texture(sampler2D p_sampler, vec3 p_weights, vec3 p_triplanar_pos) {
	vec4 samp = vec4(0.0);
	samp += texture(p_sampler, p_triplanar_pos.xy) * p_weights.z;
	samp += texture(p_sampler, p_triplanar_pos.xz) * p_weights.y;
	samp += texture(p_sampler, p_triplanar_pos.zy * vec2(-1.0, 1.0)) * p_weights.x;
	return samp;
}

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (vertex_srgb && !OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(
				pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)),
				COLOR.rgb * (1.0 / 12.92),
				lessThan(COLOR.rgb, vec3(0.04045)));
	}
	if (triplanar) {
		vec3 normal = world_triplanar ? MODEL_NORMAL_MATRIX * NORMAL : NORMAL;
		TANGENT = vec3(0.0, 0.0, -1.0) * abs(normal.x);
		TANGENT += vec3(1.0, 0.0, 0.0) * abs(normal.y);
		TANGENT += vec3(1.0, 0.0, 0.0) * abs(normal.z);
		BINORMAL = vec3(0.0, 1.0, 0.0) * abs(normal.x);
		BINORMAL += vec3(0.0, 0.0, -1.0) * abs(normal.y);
		BINORMAL += vec3(0.0, 1.0, 0.0) * abs(normal.z);
		if (world_triplanar) {
			TANGENT = inverse(MODEL_NORMAL_MATRIX) * normalize(TANGENT);
			BINORMAL = inverse(MODEL_NORMAL_MATRIX) * normalize(BINORMAL);
			uv1_power_normal = pow(abs(normal), vec3(uv1_blend_sharpness));
			uv1_triplanar_pos = w_pos * uv1_scale + uv1_offset;
		} else {
			TANGENT = normalize(TANGENT);
			BINORMAL = normalize(BINORMAL);
			uv1_power_normal = pow(abs(NORMAL), vec3(uv1_blend_sharpness));
			uv1_triplanar_pos = VERTEX * uv1_scale + uv1_offset;
		}
		uv1_power_normal /= dot(uv1_power_normal, vec3(1.0));
		uv1_triplanar_pos *= vec3(1.0, -1.0, 1.0);
	} else {
		UV = UV * uv1_scale.xy + uv1_offset.xy;
	}
}

void fragment() {

	float cut_edge = cut_y;
	if (cut_soft > 0.0) {

		cut_edge -= cut_soft * (IN_SHADOW_PASS ? 0.5 : fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))));
	}
	if (w_pos.y > cut_edge && (!IN_SHADOW_PASS || PROJECTION_MATRIX[3][3] > 0.5)) {
		discard;
	}
#ifdef HOUSE_CUT_CLOSED
	if (!FRONT_FACING && !IN_SHADOW_PASS) {

		if (w_pos.y < cut_y - cap_band - cut_soft) {
			discard;
		}
		ALBEDO = cap_col;
		ROUGHNESS = 1.0;
		METALLIC = 0.0;
		SPECULAR = 0.15;
	} else
#endif
	{
		vec4 albedo_tex = triplanar ? triplanar_texture(texture_albedo, uv1_power_normal, uv1_triplanar_pos)
			: texture(texture_albedo, UV);
		if (vertex_albedo) {
			albedo_tex *= COLOR;
		}
		ALBEDO = albedo.rgb * albedo_tex.rgb;
		METALLIC = metallic;
		SPECULAR = specular;
		float roughness_tex = dot(triplanar ? triplanar_texture(texture_roughness, uv1_power_normal, uv1_triplanar_pos)
			: texture(texture_roughness, UV), roughness_channel);
		ROUGHNESS = roughness_tex * roughness;
		if (normal_on) {
			NORMAL_MAP = triplanar ? triplanar_texture(texture_normal, uv1_power_normal, uv1_triplanar_pos).rgb
				: texture(texture_normal, UV).rgb;
			NORMAL_MAP_DEPTH = normal_scale;
		}
		if (ao_on) {
			AO = dot(triplanar ? triplanar_texture(texture_ao, uv1_power_normal, uv1_triplanar_pos)
				: texture(texture_ao, UV), ao_channel);
			AO_LIGHT_AFFECT = ao_light_affect;
		}
	}
}
