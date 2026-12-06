




















shader_type spatial;



render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled;

#include "res://shaders/ind_pane.gdshaderinc"

uniform sampler2DArray tiles : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D piece_state : filter_nearest, repeat_disable;

uniform int tall_layer = 21;
instance uniform float hall_row = 0.0;

instance uniform float hall_open = 0.0;

group_uniforms look;

uniform float clear_a : hint_range(0.0, 1.0) = 0.20;
uniform float dirt_a : hint_range(0.0, 1.0) = 0.74;

uniform float dirt_lo : hint_range(0.0, 1.0) = 0.07;
uniform float dirt_hi : hint_range(0.0, 1.0) = 0.42;
uniform vec3 glass_tint : source_color = vec3(0.10, 0.13, 0.15);



uniform vec3 sky_col : source_color = vec3(0.60, 0.69, 0.80);
uniform float shine : hint_range(0.0, 1.0) = 0.30;

uniform float picture : hint_range(0.0, 1.0) = 0.85;

uniform float gone_share : hint_range(0.0, 1.0) = 0.14;

uniform float tooth_share : hint_range(0.0, 1.0) = 0.85;
uniform float tooth_reach : hint_range(0.0, 1.0) = 0.8;
group_uniforms;

varying flat float v_layer;
varying flat float v_broken;
varying flat float v_seed;
varying float v_shade;


void vertex() {
	int pid = int(COLOR.r * 255.0 + 0.5) + int(COLOR.g * 255.0 + 0.5) * 256;
	float st = texelFetch(piece_state, ivec2(pid, int(hall_row + 0.5)), 0).r;

	if (st > 0.995 || (COLOR.b > 0.25 && hall_open > 0.5)) {
		VERTEX = vec3(0.0);
	}
	v_broken = st > 0.0015 ? 1.0 : 0.0;
	v_layer = UV2.x;
	v_seed = float(pid) * 1.37 + hall_row * 57.0;
	v_shade = COLOR.a;
}


void fragment() {
	bool tall = int(v_layer + 0.5) == tall_layer;
	float inside;
	vec4 pn = pane_at(UV, tall, vec2(fwidth(UV.x), fwidth(UV.y)), inside);

	if (inside < 0.0) {
		discard;
	}
	float dice = fract(sin(dot(vec2(pn.x * 13.0 + pn.y * 57.0 + v_seed, pn.y * 3.1 + pn.x * 0.7 + v_seed * 0.37),
		vec2(12.9898, 78.233))) * 43758.5453);
	if (dice > 1.0 - gone_share) {
		discard;
	}
	if (v_broken > 0.5) {

		vec2 q = pn.zw * 2.0 - 1.0;
		float edge = 1.0 - max(abs(q.x), abs(q.y));
		float k = (atan(q.y, q.x) / 6.2831853 + 0.5) * 7.0 + dice * 7.0;
		float tooth = 1.0 - abs(fract(k) - 0.5) * 2.0;
		float reach = fract(sin(floor(k) * 12.9898 + dice * 91.0 + v_seed) * 43758.5453);
		float keep = step(dice, tooth_share) * (0.07 + reach * reach * tooth_reach) * tooth;
		if (edge > keep) {
			discard;
		}
	}
	vec3 pic = texture(tiles, vec3(UV, v_layer)).rgb;
	float lum = dot(pic, vec3(0.3, 0.5, 0.2));
	float dirty = smoothstep(dirt_lo, dirt_hi, lum);

	dirty = clamp(dirty + (pn.w - 0.45) * 0.2, 0.0, 1.0);

	float fres = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float sheen = shine * (0.6 + 1.2 * fres * fres);
	vec3 glass = mix(glass_tint, sky_col, 0.7);
	ALBEDO = mix(glass, pic * 1.25, picture * dirty) * v_shade;
	float a = mix(clear_a + sheen, dirt_a, dirty);

	ALPHA = clamp(v_broken > 0.5 ? max(a, 0.62) : a, 0.0, 1.0);
	ROUGHNESS = 1.0;
}
