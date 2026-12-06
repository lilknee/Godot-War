





























shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "tree_sway.gdshaderinc"

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D bark_tex : source_color, filter_linear_mipmap, repeat_enable;

uniform vec2 wind_dir = vec2(0.82, -0.57);
uniform float wind_amount = 0.46;

uniform vec3 leaf_tint : source_color = vec3(0.80, 0.90, 0.62);
uniform float leaf_sat : hint_range(0.0, 1.5) = 1.0;
uniform float leaf_bright : hint_range(0.3, 2.0) = 0.82;
uniform vec3 dry_tint : source_color = vec3(0.52, 0.40, 0.21);
uniform float backlit : hint_range(0.0, 1.5) = 0.55;
uniform float alpha_cut : hint_range(0.05, 0.95) = 0.45;

uniform float leaf_px = 2048.0;



uniform float lod_keep : hint_range(0.0, 1.0) = 0.42;
uniform vec2 lod_zoom = vec2(18.0, 64.0);

uniform float density : hint_range(0.0, 1.0) = 1.0;

uniform float sway_m = 0.05;
uniform float flutter_m = 0.012;
uniform float shot_m = 0.16;
uniform float blast_m = 1.0;

uniform float wilt_s = 900.0;
uniform float wilt_max = 0.42;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
uniform vec4 fol_shot = vec4(-1.0e9, 0.0, 0.0, 0.0);
uniform vec4 fol_gone = vec4(0.0);
uniform vec4 fol_state = vec4(1.0e9, 0.0, 0.0, 0.0);
#else

instance uniform vec4 fol_shot : instance_index(0) = vec4(-1.0e9, 0.0, 0.0, 0.0);

instance uniform vec4 fol_gone : instance_index(1) = vec4(0.0);


instance uniform vec4 fol_state : instance_index(2) = vec4(1.0e9, 0.0, 0.0, 0.0);
#endif

varying float v_leaf;
varying float v_cut;
varying float v_ao;
varying float v_dry;
varying float v_rnd;
varying float v_burn;
varying float v_char;

bool fol_torn(int b) {
	int word = b / 8;
	float w = word == 0 ? fol_gone.x : (word == 1 ? fol_gone.y : (word == 2 ? fol_gone.z : fol_gone.w));
	return ((int(w + 0.5) >> (b - word * 8)) & 1) == 1;
}

void vertex() {
	vec3 pivot = CUSTOM0.xyz;
	int branch = int(CUSTOM0.w + 0.5);
	float flex = COLOR.r;
	float leaf_w = COLOR.g;
	v_rnd = COLOR.b;
	v_ao = COLOR.a;
	v_leaf = leaf_w > 0.0 ? 1.0 : 0.0;
	v_cut = UV.x < -0.5 ? 1.0 : 0.0;
	float rank = UV2.x;


	float burnt = clamp((veh_clock - fol_state.x) / 2.2, 0.0, 1.0);
	v_burn = burnt;
	v_char = v_leaf > 0.5 ? smoothstep(rank * 0.6, rank * 0.6 + 0.25, burnt) : burnt;

	float ortho_h = PROJECTION_MATRIX[3][3] > 0.5 ? 2.0 / PROJECTION_MATRIX[1][1] : 0.0;
	float keep = mix(1.0, lod_keep,
		clamp((ortho_h - lod_zoom.x) / (lod_zoom.y - lod_zoom.x), 0.0, 1.0)) * density;
	bool gone = fol_torn(branch)
		|| (v_leaf > 0.5 && (rank > keep || burnt > 0.35 + rank * 0.6));
	if (gone) {
		VERTEX = pivot;
	} else {

		float age = max(veh_clock - fol_state.y, 0.0);
		v_dry = clamp(UV2.y + wilt_max * smoothstep(0.0, wilt_s * (0.6 + 0.8 * v_rnd), age), 0.0, 1.0);


		mat3 to_local = transpose(mat3(MODEL_MATRIX));
		vec3 wpivot = (MODEL_MATRIX * vec4(pivot, 1.0)).xyz;
		vec3 off = vec3(0.0);

		vec2 wd = normalize(wind_dir + vec2(1e-5));
		float t = TIME;
		float surge = 1.0 - 0.14 * (1.0 - sin(t * 0.37) * sin(t * 0.113 + 1.7));
		float field = 0.5 + 0.5 * sin(dot(wpivot.xz, wd) * 0.31 - t * 1.7 + v_rnd * 6.2832);
		float w = wind_amount * surge * (0.45 + 0.55 * field);
		float bend = sway_m * w * flex * flex;
		vec3 wl = to_local * vec3(wd.x, 0.0, wd.y);
		off += wl * bend * (0.75 + 0.25 * sin(t * 2.3 + v_rnd * 9.1))
			+ vec3(0.0, bend * 0.35 * sin(t * 2.9 + v_rnd * 5.3), 0.0);
		if (v_leaf > 0.5) {
			float ph = dot(VERTEX, vec3(17.1, 9.7, 13.3)) + v_rnd * 31.0;
			off += NORMAL * (flutter_m * (0.3 + w) * leaf_w * sin(t * (8.0 + 5.0 * v_rnd) + ph));
		}

		float sa = veh_clock - fol_shot.x;
		if (sa >= 0.0 && sa < 2.4) {
			vec2 away = VERTEX.xz - fol_shot.zw;
			float dl = length(away);
			away = dl > 0.01 ? away / dl : vec2(0.0, 1.0);
			float reach = clamp(1.0 - dl / 9.0, 0.15, 1.0);
			float ring = exp(-sa * 2.4) * sin(sa * 12.0 + v_rnd * 2.0) * 0.55 + exp(-sa * 9.0);
			float s = fol_shot.y * shot_m * reach * ring * flex * flex;
			off += vec3(away.x, 0.12, away.y) * s;
			if (v_leaf > 0.5) {
				float ph = dot(VERTEX, vec3(23.1, 11.7, 19.3));
				off += NORMAL * (fol_shot.y * 0.03 * reach * leaf_w * exp(-sa * 3.0)
					* sin(sa * 47.0 + ph));
			}
		}

		if (veh_clock < tree_blast_live && wpivot.x > tree_blast_box.x - 2.0
				&& wpivot.z > tree_blast_box.y - 2.0 && wpivot.x < tree_blast_box.z + 2.0
				&& wpivot.z < tree_blast_box.w + 2.0) {
			vec3 tip = tree_sway_world(wpivot + vec3(0.0, 1.3, 0.0), wpivot, 1.3, 1.6 * blast_m);
			off += to_local * tip * flex * flex;
		}
		VERTEX += off;
	}
}

void fragment() {
	vec3 c;
	float rough = 0.9;
	if (v_leaf > 0.5) {
		vec4 tex = texture(leaf_tex, UV);

		vec2 dx = dFdx(UV) * leaf_px;
		vec2 dy = dFdy(UV) * leaf_px;
		float lod = max(0.5 * log2(max(dot(dx, dx), dot(dy, dy))), 0.0);
		ALPHA = clamp(tex.a * (1.0 + 0.30 * lod), 0.0, 1.0);
		ALPHA_SCISSOR_THRESHOLD = alpha_cut;
		c = tex.rgb;
		float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
		c = mix(vec3(l), c, leaf_sat) * leaf_tint * leaf_bright;

		c *= 1.0 + (v_rnd - 0.5) * 0.16 + (fol_state.z - 0.5) * vec3(0.06, 0.03, -0.05);
		c = mix(c, dry_tint * (0.55 + 1.6 * l), v_dry * 0.75);
		c *= mix(1.0, v_ao, 0.8);
		rough = 0.62;
		SPECULAR = 0.32;
		BACKLIGHT = c * backlit * (1.0 - v_char);
	} else if (v_cut > 0.5) {
		c = vec3(0.50, 0.40, 0.26);
	} else {
		c = texture(bark_tex, UV).rgb * 0.82 * mix(1.0, v_ao, 0.6);
	}

	c = mix(c, vec3(0.022, 0.019, 0.017), v_char);
	ALBEDO = c;
	ROUGHNESS = mix(rough, 0.95, v_char);
}
