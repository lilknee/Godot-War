


shader_type spatial;















render_mode diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/overgrowth.gdshaderinc"

uniform sampler2D plaster_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plaster_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plaster_rough : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(0.90, 0.80, 0.63);
uniform float metres = 3.4;
uniform float bump : hint_range(0.0, 2.0) = 0.55;



uniform float pattern : hint_range(0.0, 1.0) = 0.5;


uniform float foot_h = 0.62;
uniform float foot_dark : hint_range(0.0, 1.0) = 0.45;
uniform vec3 foot_earth : source_color = vec3(0.66, 0.53, 0.40);

uniform float stain : hint_range(0.0, 1.0) = 0.28;
uniform float stain_metres = 2.4;


uniform float streak : hint_range(0.0, 1.0) = 0.40;
uniform float streak_top = 3.55;
uniform float streak_top2 = 5.45;
uniform float streak_run = 1.5;
uniform vec3 grime : source_color = vec3(0.55, 0.50, 0.44);



uniform float brick_loss : hint_range(0.0, 1.0) = 0.55;
uniform float course_h = 0.30;
uniform float brick_l = 0.50;
uniform float joint_w = 0.045;
uniform float joint_dark : hint_range(0.0, 1.0) = 0.40;
uniform float brick_vary : hint_range(0.0, 0.5) = 0.12;
uniform vec3 brick_col : source_color = vec3(0.62, 0.54, 0.44);



uniform sampler2D brick_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform float brick_photo : hint_range(0.0, 1.0) = 1.0;
uniform float brick_metres = 2.0;
uniform vec3 brick_photo_tint : source_color = vec3(1.0, 1.0, 1.0);


uniform float trowel : hint_range(0.0, 0.3) = 0.0;


uniform float shade_ao : hint_range(0.0, 1.0) = 0.62;








uniform float base_y = 0.0;


uniform float para_wobble : hint_range(0.0, 2.0) = 1.0;

varying vec3 v_world;
varying vec3 v_wn;

varying float v_top;

float legible(float size_m, float px) {
	return 1.0 - smoothstep(size_m * 0.55, size_m * 2.4, px);
}




float para_wander(float s) {
	return para_wobble * (0.06 * vnoise(vec2(s * 0.45, 1.7)) + 0.022 * vnoise(vec2(s * 1.9, 4.1)));
}



float para_bite(float s, float e) {
	float b = smoothstep(0.6, 0.85, vnoise(vec2(s * 2.1, 9.3 + e * 17.0)));
	return para_wobble * 0.11 * b * (0.55 + 0.45 * vnoise(vec2(s * 6.0, 2.0 + e * 3.0)));
}



float para_drop(float s, float e) {
	return para_wander(s) + para_bite(s, 0.0) * clamp(1.0 - e * 2.0, 0.0, 1.0)
			+ para_bite(s, 1.0) * clamp(e * 2.0 - 1.0, 0.0, 1.0);
}


void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);



	float top_k = 1.0 - COLOR.r;
	v_top = top_k;
	if (top_k > 0.002) {
		float s = v_world.x + v_world.z;
		float e = COLOR.g;
		VERTEX.y -= para_drop(s, e) * top_k / max(length(MODEL_MATRIX[1].xyz), 1e-3);
		v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;

		vec3 along = normalize(MODEL_MATRIX[0].xyz);
		float slope = (para_drop(s + 0.04, e) - para_drop(s - 0.04, e)) * 12.5 * (along.x + along.z);
		vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
		v_wn = normalize(n + along * slope * max(n.y, 0.0));
	}
}


void fragment() {
	vec3 an = abs(v_wn);

	vec2 uv;
	vec3 tu;
	vec3 tv;
	float along;
	if (an.y > max(an.x, an.z)) {
		uv = v_world.xz / metres;
		tu = vec3(1.0, 0.0, 0.0);
		tv = vec3(0.0, 0.0, -1.0);
		along = v_world.x + v_world.z;
	} else if (an.x > an.z) {
		uv = vec2(v_world.z, -v_world.y) / metres;
		tu = vec3(0.0, 0.0, 1.0);
		tv = vec3(0.0, 1.0, 0.0);
		along = v_world.z;
	} else {
		uv = vec2(v_world.x, -v_world.y) / metres;
		tu = vec3(1.0, 0.0, 0.0);
		tv = vec3(0.0, 1.0, 0.0);
		along = v_world.x;
	}
	vec3 tex = texture(plaster_albedo, uv).rgb;
	vec3 mean = textureLod(plaster_albedo, uv, 9.0).rgb;
	vec3 alb = mix(mean, tex, pattern) * tint;
	vec3 nm = texture(plaster_normal, uv).xyz * 2.0 - 1.0;
	nm.xy *= mix(0.4, 1.0, pattern);
	float rough = texture(plaster_rough, uv).r;

	float y = v_world.y - base_y;



	if (an.y < 0.6 && brick_loss > 0.0) {
		float px = max(fwidth(along), fwidth(y));
		float lg = legible(course_h * 0.5, px);
		float row = floor(y / course_h);
		float bx = along / brick_l + mod(row, 2.0) * 0.5 + hash12(vec2(row, 5.1)) * 0.3;
		float cix = floor(bx);
		vec2 fr = vec2(fract(bx) * brick_l, fract(y / course_h) * course_h);
		vec2 dm = min(fr, vec2(brick_l, course_h) - fr);
		float aa = max(px, 0.001);
		float jl = 1.0 - smoothstep(joint_w * 0.5 - aa, joint_w * 0.5 + aa, min(dm.x, dm.y));
		float joint = mix(clamp(joint_w / course_h + joint_w / brick_l, 0.0, 1.0), jl, lg);
		float tone = (hash12(vec2(cix, row) + 9.1) - 0.5) * 2.0 * brick_vary * lg;
		vec3 brick = brick_col * (1.0 + tone) * (1.0 - joint * joint_dark);
		float pn = fbm2(vec2(along * 0.45, y * 0.7) + vec2(3.3, 17.1)) * 0.5 + 0.5;
		float lose = brick_loss * (0.35 + 0.9 * (1.0 - smoothstep(0.0, 1.1, y)));
		float bare = smoothstep(1.0 - lose * 0.55, 1.1 - lose * 0.55, pn);
		vec3 bphoto = texture(brick_albedo, vec2(along, -y) / brick_metres).rgb * brick_photo_tint;
		alb = mix(alb, mix(brick, bphoto, brick_photo), bare);
	}

	float edge = foot_h * (0.75 + 0.5 * vnoise(vec2(along * 1.3, 3.7)));
	float foot = 1.0 - smoothstep(edge * 0.35, edge, y);
	alb = mix(alb, alb * foot_earth * 1.25, foot * foot_dark);

	alb *= 1.0 + trowel * (vnoise(vec2(along * 0.35, y * 1.7) + vec2(5.3, 1.9)) - 0.5) * 2.0;

	alb *= 1.0 + 0.08 * v_top * smoothstep(0.55, 0.95, v_wn.y);

	float st = fbm2(vec2(along, y * 1.4) / stain_metres + vec2(11.7, 3.1)) * 0.5 + 0.5;
	alb *= 1.0 - stain * smoothstep(0.52, 0.82, st);


	float k1 = y < streak_top + 0.05 ? exp(-(streak_top - y) / streak_run) : 0.0;
	float k2 = (y > streak_top + 0.3 && y < streak_top2 + 0.05)
			? exp(-(streak_top2 - y) / streak_run) : 0.0;
	float lines = smoothstep(0.55, 0.85, vnoise(vec2(along * 2.7, 0.5)))
			* (0.6 + 0.4 * vnoise(vec2(along * 0.6, y * 0.8)));
	float runs = max(k1, k2) * lines * streak;
	alb = mix(alb, alb * grime, runs);

	if (overgrowth > 0.0) {
		overgrow(alb, rough, along, y, v_wn.y, v_world.xz);
	}

	ALBEDO = alb;



	ROUGHNESS = clamp(max(rough, 0.86) + foot * 0.05, 0.0, 1.0);
	SPECULAR = 0.22;
	vec3 n = normalize(v_wn + (tu * nm.x + tv * nm.y) * bump);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float stand = 1.0 - smoothstep(0.55, 0.9, an.y);
	AO = clamp(1.0 - stand * (1.0 - shade_ao) - foot * 0.10 * stand, 0.25, 1.0);
	AO_LIGHT_AFFECT = 0.0;
}
