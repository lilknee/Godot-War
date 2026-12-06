shader_type spatial;







render_mode diffuse_burley, specular_schlick_ggx, cull_back, world_vertex_coords;
























#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/snow.gdshaderinc"

uniform sampler2D stone_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_orm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float stone_metres = 1.55;
uniform float sand_metres = 2.2;
uniform float normal_scale = 0.75;
uniform float sand_normal_scale = 0.9;

uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float sand_climb = 0.62;




uniform float top_sand : hint_range(0.0, 1.0) = 0.45;
uniform float sand_cover : hint_range(0.0, 1.0) = 0.58;
uniform float drift_scale = 0.017;
uniform vec3 sand_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float bleach : hint_range(0.0, 0.5) = 0.08;
uniform float streak : hint_range(0.0, 0.4) = 0.10;






uniform float age_contrast : hint_range(0.0, 1.0) = 0.0;
uniform float age_mottle : hint_range(0.0, 1.0) = 0.0;
uniform float age_edges : hint_range(0.0, 1.0) = 0.0;
uniform float age_detail : hint_range(0.0, 1.0) = 0.0;
uniform float age_sat : hint_range(0.0, 1.5) = 1.0;


































uniform sampler2D destr_map : hint_default_black, filter_nearest, repeat_disable;
uniform float destr_half = 21.0;
uniform float destr_active = 0.0;
uniform float destr_core = 0.0;
uniform float destr_throw = 3.2;
uniform float destr_spin = 4.5;
uniform float destr_gravity = 11.0;






uniform float destr_reach = 6.0;









uniform float destr_reach_far = 14.0;





uniform float destr_fly_share : hint_range(0.0, 1.0) = 0.15;

uniform float destr_fly_kick : hint_range(1.0, 6.0) = 2.55;


uniform float destr_breach_h = 3.4;
uniform float destr_breach_at = 0.55;





uniform float destr_bond = 1.0;



uniform float destr_wander = 0.55;


uniform float destr_rollover = 3600.0;
#include "res://shaders/destr_field.gdshaderinc"


















uniform sampler2D way_map : hint_default_black, filter_linear, repeat_disable;
uniform float way_half = 21.0;
uniform float way_active = 0.0;
uniform float way_cut = 1.0;

varying vec3 world_pos;
varying vec3 world_nrm;
varying vec4 inst;
varying vec3 inst_col;
varying float breach;
varying float graded;




varying float v_base;





vec3 spin_about(vec3 v, vec3 axis, float ang) {
	float c = cos(ang);
	return v * c + cross(axis, v) * sin(ang) + axis * dot(axis, v) * (1.0 - c);
}





















vec2 destr_uv(vec3 p) {
	float span = destr_half * 2.0;
	float cell = destr_cell_m();
	float amp = min(0.85 * cell, destr_wander);
	vec2 q = p.xz * 0.9 + vec2(p.y * 0.7, -p.y * 0.45);
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	vec2 j = mix(mix(hash22(i), hash22(i + vec2(1.0, 0.0)), f.x),
			mix(hash22(i + vec2(0.0, 1.0)), hash22(i + vec2(1.0, 1.0)), f.x), f.y);
	return (p.xz + (j - 0.5) * (2.0 * amp)) / span + 0.5;
}








float destr_age(float stamped, float now) {
	float age = now - stamped;
	return age + ((age < -0.5 * destr_rollover) ? destr_rollover : 0.0);
}


void vertex() {
	vec3 wp = VERTEX;
	vec3 wn = NORMAL;
	breach = 0.0;
	v_base = (destr_core > 0.5) ? UV2.x : floor(INSTANCE_CUSTOM.x / 8.0) * 0.1;



	if (destr_active > 0.5 && (destr_bond < 0.5 || destr_core < 0.5)) {







		vec3 c = MODEL_MATRIX[3].xyz;
		vec4 d;
		if (destr_bond > 0.5) {



			d = destr_read(destr_uv(c));
		} else {
			vec2 probe = (destr_core > 0.5) ? wp.xz : c.xz;
			vec2 jitter = (destr_core > 0.5)
					? vec2(vnoise(wp.xz * 5.3), vnoise(wp.xz * 5.3 + 31.7)) - 0.5
					: vec2(fract(INSTANCE_CUSTOM.x), fract(INSTANCE_CUSTOM.y)) - 0.5;
			vec2 uv = probe / (destr_half * 2.0) + 0.5
					+ jitter * (1.7 * destr_cell_m() / (destr_half * 2.0));
			d = destr_read(uv);
		}

		if (destr_core > 0.5) {
			breach = d.g;
		} else if (d.r > 0.0 && d.g > 0.0) {





			float roll = fract(INSTANCE_CUSTOM.x * 0.7548777
					+ INSTANCE_CUSTOM.y * 0.5698403);









			bool bare = destr_bond > 0.5 && d.g > destr_breach_at
					&& (c.y - v_base < destr_breach_h * d.g || d.g > 0.999);
			if (bare || roll < d.g) {












				vec2 packed = vec2(d.b * 2.0 - 1.0, d.a * 2.0 - 1.0);
				float hurl = clamp(length(packed), 0.04, 1.0);
				vec3 dir = normalize(vec3(packed.x, 0.0, packed.y)
						+ vec3(0.0001, 0.0, 0.0));




				float kick = destr_throw * hurl
						* (0.35 + 0.9 * d.g) * (1.35 - roll * 0.7);













				float fly = fract(INSTANCE_CUSTOM.x * 0.3417234
						+ INSTANCE_CUSTOM.y * 0.8291677 + 0.137);
				float far = (fly < destr_fly_share)
						? 1.0 + (destr_fly_kick - 1.0) * hurl : 0.0;
				kick *= max(far, 1.0);





				float lift = mix(0.55, 0.34, clamp(far - 1.0, 0.0, 1.0));
				float reach = mix(destr_reach, max(destr_reach_far, destr_reach),
						clamp(far - 1.0, 0.0, 1.0));
				vec3 vel = dir * kick + vec3(0.0, kick * lift, 0.0);





				float h = max(c.y - v_base, 0.05);
				float land = (vel.y + sqrt(vel.y * vel.y
						+ 2.0 * destr_gravity * h)) / destr_gravity;
				float age = (destr_bond > 0.5) ? destr_age(d.r, TIME) : TIME - d.r;
				float t = clamp(age, 0.0, land);

				vec3 off = vel * t - vec3(0.0, 0.5 * destr_gravity * t * t, 0.0);




				float travel = length(off.xz);
				off.xz *= min(reach, travel) / max(travel, 0.0001);
				off.y = max(off.y, -reach);
				vec3 axis = normalize(cross(vec3(0.0, 1.0, 0.0), dir)
						+ vec3(0.0, 0.0001, 0.0));
				float ang = destr_spin * (0.5 + roll) * t;
				vec3 rel = spin_about(wp - c, axis, ang);
				wp = c + rel + off;
				wn = spin_about(wn, axis, ang);
			}
		}
	}










	graded = 0.0;
	if (way_active * way_cut > 0.5 && destr_core < 0.5) {
		vec2 org = MODEL_MATRIX[3].xz;
		graded = textureLod(way_map, org / (way_half * 2.0) + 0.5, 0.0).r;
	}

	world_pos = wp;
	world_nrm = normalize(wn);
	VERTEX = wp;
	NORMAL = wn;
	inst = INSTANCE_CUSTOM;
	inst_col = COLOR.rgb;
}


vec2 gradient_of(vec3 n, float scale) {
	return vec2(n.x, -n.y) * (scale / max(n.z, 0.05));
}


void fragment() {




	if (way_active * way_cut > 0.5) {
		float g = (destr_core > 0.5)
				? texture(way_map, world_pos.xz / (way_half * 2.0) + 0.5).r
				: graded;
		if (g > 0.5) {
			discard;
		}
	}











	if (destr_bond > 0.5) {







		if (destr_core > 0.5 && destr_active > 0.5) {
			vec4 dc = destr_read(destr_uv(world_pos));
			if (dc.g > destr_breach_at && (world_pos.y - v_base < destr_breach_h * dc.g || dc.g > 0.999)
					&& destr_age(dc.r, TIME) >= 0.0) {
				discard;
			}
		}
	} else if (breach > destr_breach_at
			&& (world_pos.y - v_base < destr_breach_h * breach || breach > 0.999)) {
		discard;
	}

	vec3 n = normalize(world_nrm);
	vec3 an = abs(n);















	vec3 fn = (an.y >= an.x && an.y >= an.z)
			? vec3(0.0, sign(n.y), 0.0)
			: ((an.x >= an.z) ? vec3(sign(n.x), 0.0, 0.0)
				: vec3(0.0, 0.0, sign(n.z)));
	vec3 tang = (abs(fn.x) > 0.5) ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 bitang = cross(fn, tang);
	vec2 p = vec2(dot(world_pos, tang), dot(world_pos, bitang));

	vec2 uv = p / stone_metres + inst.xy;
	vec3 alb = texture(stone_albedo, uv).rgb;
	vec3 orm = texture(stone_orm, uv).rgb;
	vec2 grad = gradient_of(texture(stone_normal, uv).xyz * 2.0 - 1.0, normal_scale);




	float drift = clamp((fbm2(world_pos.xz * drift_scale) * 0.5 + 0.5
			+ sand_cover - 1.0) / 0.45 + 0.5, 0.0, 1.0);
	float rough_edge = vnoise(world_pos.xz * 2.7) * 0.5 + vnoise(world_pos.xz * 9.1) * 0.5;
	float up = smoothstep(0.20, 0.72, n.y);




	float foot = (1.0 - smoothstep(0.0,
			max(sand_climb * (0.55 + 0.9 * rough_edge), 0.001),
			max(world_pos.y, 0.0))) * step(0.0005, sand_climb);
	float sand_amt = clamp((up * top_sand + foot * 0.85) * (0.45 + 0.8 * drift)
			+ inst.z, 0.0, 1.0);

	vec2 suv = p / sand_metres + inst.xy * 0.37;
	vec3 salb = texture(sand_albedo, suv).rgb * sand_tint;
	vec2 sgrad = gradient_of(texture(sand_normal, suv).xyz * 2.0 - 1.0,
			sand_normal_scale);








	alb *= 1.0 + (bleach + inst.w * 0.16) * up * vec3(1.0, 0.93, 0.79);
	float wash = vnoise(vec2(world_pos.x + world_pos.z, world_pos.y * 0.30) * 3.1);
	alb *= 1.0 - streak * wash * (1.0 - up);


	if (age_detail > 0.0) {

		vec2 duv = uv * 2.9 + vec2(0.37, 0.61);
		float fine = dot(texture(stone_albedo, duv).rgb, vec3(0.333));
		alb *= mix(1.0, 0.62 + 0.76 * fine, age_detail);
		grad += gradient_of(texture(stone_normal, duv).xyz * 2.0 - 1.0, normal_scale * age_detail * 0.8);
	}
	if (age_mottle > 0.0) {

		float m = fbm2(vec2(world_pos.x + world_pos.y * 0.6, world_pos.z - world_pos.y * 0.4) * 0.42) * 0.5 + 0.5;
		float wpatch = smoothstep(0.42, 0.78, m) * (1.0 - up * 0.6);
		float grey = dot(alb, vec3(0.30, 0.59, 0.11));
		alb = mix(alb, vec3(grey) * vec3(0.86, 0.85, 0.83), wpatch * age_mottle * 0.55);
		alb *= 1.0 - wpatch * age_mottle * 0.34;

		alb *= 1.0 + (1.0 - smoothstep(0.18, 0.46, m)) * age_mottle * 0.14;
	}
	if (age_edges > 0.0) {

		float edge = smoothstep(0.04, 0.32, 1.0 - dot(n, fn));
		float worn = vnoise(world_pos.xz * 6.3 + world_pos.y * 4.1);
		alb *= 1.0 - edge * age_edges * (0.42 - 0.30 * worn);
	}
	if (age_contrast > 0.0) {
		alb = max(alb + (alb - vec3(0.42)) * age_contrast * 0.85, vec3(0.02));
	}
	if (age_sat != 1.0) {
		alb = mix(vec3(dot(alb, vec3(0.30, 0.59, 0.11))), alb, age_sat);
	}



	sgrad *= 1.0 + (snow_relief - 1.0) * snow_amount;

	alb = mix(alb, salb, sand_amt);
	grad = mix(grad, sgrad, sand_amt);














	alb = snow_albedo(alb, sand_amt, up, world_pos);

	ALBEDO = alb * inst_col * tint;
	ROUGHNESS = snow_rough(mix(clamp(orm.g, 0.35, 1.0), 0.94, sand_amt), sand_amt);
	METALLIC = 0.0;
	SPECULAR = 0.30;






	AO = mix(mix(1.0, orm.r, 0.55), 1.0, sand_amt * 0.6);
	AO_LIGHT_AFFECT = 0.45;
	NORMAL = normalize((VIEW_MATRIX
			* vec4(normalize(n + tang * grad.x + bitang * grad.y), 0.0)).xyz);
}
