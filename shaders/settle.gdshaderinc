


























































































uniform sampler2D settle_map : hint_default_white, filter_linear, repeat_disable;
uniform float settle_half = 130.0;
uniform float settle_in = 2.4;
uniform float settle_out = 3.6;
uniform float settle_px = 512.0;




#ifdef WALL_FOOT
varying vec4 foot_field;
varying vec2 foot_out;
#endif




uniform float settle_active : hint_range(0.0, 1.0) = 0.0;




uniform float settle_amount : hint_range(0.0, 1.0) = 0.0;














uniform float settle_wobble : hint_range(0.0, 2.0) = 0.62;
uniform float settle_wobble_scale : hint_range(0.02, 2.0) = 0.42;
uniform float settle_bite : hint_range(0.0, 1.0) = 0.26;
uniform float settle_bite_scale : hint_range(0.1, 6.0) = 1.85;














uniform float settle_sweeps : hint_range(0.0, 1.0) = 0.82;
uniform vec3 settle_pad_tint : source_color = vec3(0.86, 0.83, 0.78);
uniform float settle_pad_amt : hint_range(0.0, 1.0) = 0.55;


uniform float settle_pad_soft : hint_range(0.05, 3.0) = 0.85;

uniform float settle_grain : hint_range(0.0, 1.0) = 0.34;
uniform float settle_grain_scale : hint_range(0.05, 4.0) = 0.95;


uniform float settle_wear : hint_range(0.0, 1.0) = 0.0;
uniform float settle_wear_reach : hint_range(0.3, 3.6) = 2.2;

uniform float settle_stones : hint_range(0.0, 1.0) = 0.0;











uniform float settle_bank : hint_range(0.0, 1.0) = 0.62;








uniform vec3 settle_bank_tint : source_color = vec3(1.0, 0.99, 0.97);
uniform float settle_bank_lift : hint_range(0.0, 0.5) = 0.08;
uniform float settle_bank_smooth : hint_range(0.0, 1.0) = 0.45;



















uniform float settle_trod : hint_range(0.0, 1.0) = 0.85;

uniform float settle_trod_reach : hint_range(0.1, 1.5) = 0.62;


uniform float settle_trod_depth : hint_range(0.0, 0.6) = 0.22;

uniform float settle_trod_cell : hint_range(0.2, 1.0) = 0.38;
uniform float settle_trod_len : hint_range(0.1, 0.5) = 0.27;
uniform float settle_trod_wid : hint_range(0.05, 0.25) = 0.11;












uniform float settle_relief : hint_range(0.0, 4.0) = 0.30;
















uniform float settle_ao : hint_range(0.0, 1.0) = 0.35;
uniform float settle_ao_reach : hint_range(0.1, 3.0) = 0.40;
uniform float settle_rough : hint_range(0.0, 1.0) = 0.38;


















uniform vec3 settle_dirt_tint : source_color = vec3(0.40, 0.35, 0.29);
uniform vec3 settle_mud_tint : source_color = vec3(0.24, 0.20, 0.16);
uniform float settle_dirt_reach : hint_range(0.2, 2.9) = 2.6;
uniform float settle_dirt_scale : hint_range(0.05, 2.0) = 0.42;
uniform float settle_dirt_cover : hint_range(0.0, 1.0) = 0.5;
uniform float settle_dirt_amt : hint_range(0.0, 1.0) = 0.92;
uniform vec3 settle_chip_tint : source_color = vec3(0.66, 0.65, 0.62);
uniform float settle_chips : hint_range(0.0, 1.0) = 0.2;











uniform float settle_path_range = 3.0;
uniform float settle_path_w : hint_range(0.2, 2.0) = 0.95;
uniform float settle_path_soft : hint_range(0.05, 1.0) = 0.42;
uniform float settle_path_wobble : hint_range(0.0, 1.0) = 0.38;
uniform float settle_path_sweep : hint_range(0.0, 1.0) = 0.42;
uniform float settle_path_prints : hint_range(0.0, 1.0) = 0.95;






float settle_boot(vec2 p, vec2 along, float keep, float salt) {
	float cell = max(settle_trod_cell, 0.05);
	vec2 id = floor(p / cell);
	float roll = hash12(id * 1.37 + vec2(salt, salt * 2.9));
	if (roll > keep) {
		return 0.0;
	}
	vec2 h = hash22(id + vec2(salt * 0.71, salt));
	float half_len = settle_trod_len * 0.5;
	float room = max(1.0 - settle_trod_len / cell, 0.0);
	vec2 c = (id + 0.5 + (h - 0.5) * room) * cell;

	float a = (h.x - 0.5) * 1.05 + (h.y > 0.5 ? 3.14159265 : 0.0);
	vec2 fwd = vec2(along.x * cos(a) - along.y * sin(a),
			along.x * sin(a) + along.y * cos(a));
	vec2 d = p - c;
	float t = dot(d, fwd) / half_len;
	float s = dot(d, vec2(-fwd.y, fwd.x));


	float w = settle_trod_wid * 0.5 * mix(0.74, 1.0, smoothstep(-0.7, 0.1, t))
			* (1.0 - 0.28 * exp(-(t + 0.28) * (t + 0.28) * 26.0));
	float e = length(vec2(t, s / max(w, 1e-3)));

	return (1.0 - smoothstep(0.72, 1.0, e)) * mix(0.62, 1.0, roll / max(keep, 1e-3))
			* mix(1.0, 0.8, smoothstep(0.0, 1.0, t));
}


#ifdef WALL_FOOT


float foot_noise(vec2 p) {
	return (vnoise(p) + 0.5 * vnoise(mat2(vec2(0.86, 0.51), vec2(-0.51, 0.86)) * p * 2.03)) * 1.3333 - 1.0;
}
#define SETTLE_NOISE foot_noise


float foot_stones(vec2 p, float keep) {
	vec2 id = floor(p);
	float roll = hash12(id + vec2(7.3, 2.1));
	if (roll > keep) {
		return 0.0;
	}
	vec2 h = hash22(id + vec2(3.9, 8.7));
	vec2 d = (p - id - 0.25 - h * 0.5) * vec2(1.0, 0.75 + h.x * 0.6);
	float r = 0.14 + 0.2 * roll / max(keep, 1e-3);
	return 1.0 - smoothstep(r * 0.55, r, length(d));
}
#else
#define SETTLE_NOISE fbm2
#endif










vec2 settle_cut(inout vec3 alb, out vec2 bank_grad, out float trod, inout vec3 orm,
		vec3 wp, out vec4 dirt) {


	float px = fwidth(wp.x) + fwidth(wp.z);
	bank_grad = vec2(0.0);
	trod = 0.0;
	dirt = vec4(0.0);
#ifdef WALL_FOOT
	if (settle_amount <= 0.0) {
		return vec2(0.0);
	}
	vec4 f = vec4((foot_field.x + settle_in) / (settle_in + settle_out), foot_field.yzw);
#else
	if (settle_active <= 0.0 || settle_amount <= 0.0) {
		return vec2(0.0);
	}
	vec2 fuv = wp.xz / (settle_half * 2.0) + 0.5;
	vec4 f = texture(settle_map, fuv);
#endif




	float path = 0.0;
	if (f.a < 0.998) {
		float pd = f.a * settle_path_range
				+ SETTLE_NOISE(wp.xz * 0.85 + vec2(3.1, 9.4)) * settle_path_wobble;
		path = (1.0 - smoothstep(settle_path_w - settle_path_soft,
				settle_path_w + settle_path_soft, pd)) * settle_amount;
		if (path > 0.002) {

#ifdef WALL_FOOT
			vec2 across = foot_out;
#else
			float st = 1.5 / settle_px;
			vec2 across = vec2(texture(settle_map, fuv + vec2(st, 0.0)).a - f.a,
					texture(settle_map, fuv + vec2(0.0, st)).a - f.a);
#endif
			vec2 along = length(across) > 1e-6 ? normalize(vec2(-across.y, across.x))
					: vec2(1.0, 0.0);
			float dens = settle_path_prints * path;
			float m = max(settle_boot(wp.xz, along, dens, 41.0),
					settle_boot(wp.xz + settle_trod_cell * vec2(0.5, 0.31), along,
						dens * 0.85, 59.0));
			m = mix(dens * 0.3, m, 1.0 - smoothstep(settle_trod_wid * 0.5,
					settle_trod_wid * 2.2, px));
			trod = max(trod, m * settle_trod_depth * 1.2 * settle_amount);
		}
	}

	if (f.r >= 0.998) {
		return vec2(path * settle_path_sweep, 0.0);
	}

#ifdef WALL_FOOT


	float na = vnoise(wp.xz * settle_wobble_scale);
	float nb = vnoise(wp.xz * 1.9 + vec2(7.1, 1.9));
	float nc = px < 0.3 ? vnoise(wp.xz * 5.3 + vec2(1.3, 8.2)) : 0.5;
#endif
	float span = settle_in + settle_out;




	float raw = f.r * span - settle_in;
	float k = settle_amount * f.g;









#ifdef WALL_FOOT
	vec2 slope = foot_out;
#else
	float step_uv = 1.5 / settle_px;
	vec2 slope = vec2(
			texture(settle_map, fuv + vec2(step_uv, 0.0)).r - f.r,
			texture(settle_map, fuv + vec2(0.0, step_uv)).r - f.r);
#endif
	float slen = length(slope);
	vec2 out_dir = slen > 1e-6 ? slope / slen : vec2(1.0, 0.0);





	if (settle_trod > 0.0) {
		float tw = raw + SETTLE_NOISE(wp.xz * 1.3 + vec2(5.7, 2.3)) * 0.22;
		float dens = settle_trod * (1.0 - smoothstep(0.0, settle_trod_reach, tw))
				* smoothstep(-0.15, 0.0, raw);
		if (dens > 0.002) {
			vec2 along = vec2(-out_dir.y, out_dir.x);
			float m = max(settle_boot(wp.xz, along, dens, 0.0),
					settle_boot(wp.xz + settle_trod_cell * vec2(0.5, 0.31), along,
						dens * 0.8, 17.0));



			float sharp = 1.0 - smoothstep(settle_trod_wid * 0.5,
					settle_trod_wid * 2.2, px);
			m = mix(dens * 0.22, m, sharp);
			trod = max(trod, m * settle_trod_depth * k);
		}
	}

#ifdef WALL_FOOT
	float warp = (na * 2.0 - 1.0) * settle_wobble + (nb * 2.0 - 1.0) * settle_bite;
#else
	float warp = fbm2(wp.xz * settle_wobble_scale) * settle_wobble
			+ fbm2(wp.xz * settle_bite_scale) * settle_bite;
#endif
	float soft = max(settle_pad_soft, 0.02);





	float pad = 1.0 - smoothstep(-soft, 0.0, raw + abs(warp));
#ifdef WALL_FOOT



	float tuft = smoothstep(0.42, 0.58, nb * 0.72 + nc * 0.28 + raw * 0.05);
	pad = max(pad, settle_wear * (1.0 - smoothstep(0.15, settle_wear_reach, raw + warp * 2.2))
			* (1.0 - tuft * smoothstep(0.1, 0.9, raw)));
#endif






	float reach = max(settle_out, 0.05);
	float u = clamp((raw + warp) / reach, 0.0, 1.0);


	float under = smoothstep(-soft, 0.0, raw);
	float skirt = (1.0 - smoothstep(0.0, 1.0, u)) * under * k;
	pad *= k;











	float dh = -6.0 * u * (1.0 - u) / reach;
	bank_grad = out_dir * dh * settle_relief * under * k;






#ifdef WALL_FOOT
	float churn = (na * 2.0 - 1.0) * settle_grain;
#else
	float churn = fbm2(wp.xz * settle_grain_scale) * settle_grain;
#endif
	alb = mix(alb, alb * settle_pad_tint * (1.0 + churn), pad * settle_pad_amt);


	float contact = 1.0 - smoothstep(0.0, max(settle_ao_reach, 0.02), abs(raw));
	orm.r *= 1.0 - contact * k * settle_ao;
	orm.g = mix(orm.g, 1.0, pad * settle_rough);





	float db = settle_amount * f.b;
	if (db > 0.002) {
#ifdef WALL_FOOT
		float dn = na * 0.6 + nb * 0.4;
		float dm = nb * 0.5 + nc * 0.5;
#else
		float dn = fbm2(wp.xz * settle_dirt_scale + vec2(11.3, 4.1)) * 0.5 + 0.5;
		float dm = fbm2(wp.xz * settle_dirt_scale * 3.1 + vec2(2.9, 7.7)) * 0.5 + 0.5;
#endif



		float patch = smoothstep(1.0 - settle_dirt_cover - 0.05, 1.0 - settle_dirt_cover + 0.05,
				dn * 0.65 + dm * 0.35);

		float reach_d = settle_dirt_reach * (0.6 + 0.6 * dn);
		float near = (1.0 - smoothstep(reach_d * 0.45, reach_d, raw)) * smoothstep(-0.05, 0.12, raw);

		float foot = (1.0 - smoothstep(0.0, 0.45, raw)) * smoothstep(-0.05, 0.12, raw);
		float cover = max(patch * near, foot * 0.7);

		float wet = (1.0 - smoothstep(0.0, 0.6, raw)) * smoothstep(0.45, 0.75, dm);
		vec3 col = mix(settle_dirt_tint, settle_mud_tint, wet) * (0.86 + 0.28 * dm);


		float ch = step(1.0 - settle_chips * near, hash12(floor(wp.xz / 0.17) + vec2(31.7, 3.3)));
		ch = mix(settle_chips * near * 0.5, ch, 1.0 - smoothstep(0.06, 0.25, px));
		col = mix(col, settle_chip_tint, ch * 0.7);
#ifdef WALL_FOOT




		float clod = nc;
		col *= (0.58 + 0.84 * clod) * mix(0.52, 1.0, smoothstep(0.0, 0.6, raw));
		cover = max(cover * mix(1.0, 0.18, tuft * smoothstep(0.1, 0.9, raw)), foot * 0.85);
		float sharp = 1.0 - smoothstep(0.03, 0.09, px);
		float stones = 0.0;
		if (sharp > 0.0) {
			stones = max(foot_stones(wp.xz / 0.19, settle_stones * near),
					foot_stones(wp.xz / 0.43 + vec2(5.1, 2.7), settle_stones * near * 0.5));
		}
		col = mix(col, settle_chip_tint * (0.7 + 0.5 * clod), mix(settle_stones * near * 0.25, stones, sharp));
		cover = max(cover, stones * sharp * near);
#endif
		dirt = vec4(col, clamp(max(cover * settle_dirt_amt, ch * near * 0.6) * db, 0.0, 1.0));

		dirt.a *= 1.0 - path * 0.5;
	}

	return vec2(max(pad, path * settle_path_sweep), skirt);
}
















void settle_finish(inout vec3 alb, inout vec2 grad, vec2 settled, vec2 bank_grad,
		float trod, vec4 dirt) {
	float s = settled.y * (1.0 - smoothstep(0.0, 0.04, trod));
	grad = grad * (1.0 - s * settle_bank_smooth) + bank_grad;
	alb *= mix(vec3(1.0), settle_bank_tint * (1.0 + settle_bank_lift), s);

	alb = mix(alb, dirt.rgb, dirt.a);
	grad *= 1.0 - dirt.a * 0.3;
}
