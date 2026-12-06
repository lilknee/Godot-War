


group_uniforms rooms_real;
uniform sampler2DArray rooms_normal : filter_linear_mipmap, repeat_enable;
uniform float rooms_real = 0.0;

uniform float rooms_relief_far : hint_range(0.01, 0.2) = 0.034;
uniform float rooms_kit = 0.0;

uniform float rooms_metres[28];
uniform float rooms_floor_tone : hint_range(0.3, 2.0) = 1.22;

uniform float rooms_floor_sat : hint_range(0.0, 1.0) = 0.66;
uniform float rooms_wall_tone : hint_range(0.3, 2.0) = 0.92;
uniform float rooms_bump : hint_range(0.0, 2.0) = 1.0;
uniform float rooms_ao : hint_range(0.0, 1.0) = 0.6;

uniform float rooms_worn : hint_range(0.0, 2.0) = 1.0;
uniform vec3 rooms_dust : source_color = vec3(0.60, 0.58, 0.55);
group_uniforms;

struct RoomTex {
	vec3 rgb;
	float tint;
	vec2 nxy;
	float rough;
};


RoomTex room_tex(vec2 q, vec2 gx, vec2 gy, int layer, vec2 f) {
	vec2 k = f / rooms_metres[layer];
	vec3 uv = vec3(q * k, float(layer));
	vec4 a = textureGrad(rooms_albedo, uv, gx * k, gy * k);
	RoomTex t;
	t.rgb = a.rgb;
	t.tint = a.a;
	t.nxy = vec2(0.0);
	t.rough = 0.68;
	float px = max(length(gx), length(gy));
	float near = 1.0 - smoothstep(rooms_relief_far * 0.6, rooms_relief_far, px);
	if (near > 0.0) {

		vec4 b = textureLod(rooms_normal, uv, log2(max(px * abs(k.x) * float(textureSize(rooms_normal, 0).x), 1.0e-6)));
		t.nxy = (b.rg * 2.0 - 1.0) * near;
		t.rough = mix(t.rough, b.b, near);
	}
	return t;
}


vec4 room_data(vec2 q, vec2 gx, vec2 gy, float metres) {
	float px = max(length(gx), length(gy));
	return textureLod(rooms_normal, vec3(q / metres, 26.0), log2(max(px / metres * float(textureSize(rooms_normal, 0).x), 1.0e-6)));
}


vec3 room_wall_real(vec2 q, vec2 gx, vec2 gy, int side, vec3 paint, float hy, float dc, inout float rough, out vec2 tn,
		out float ao) {
	int look = side & 31;
	int level = (side >> 7) & 3;
	bool walled = level < 3;
	float lv = walled ? float(level) : 0.0;
	vec2 f = vec2(1.0, -1.0);

	float rid = hash12(paint.rg * 91.7 + vec2(paint.b * 13.1, 2.3));
	vec2 qr = q + vec2(rid * 7.3, 0.0);
	bool tiles = look == 31 && hy < rooms_kitchen_h;
	int lay = look == 31 ? (tiles ? 22 : 18) : look - 1;
	RoomTex t = room_tex(qr, gx, gy, lay, f);
	vec3 own = paint * rooms_wall_tone;
	vec3 c = t.rgb * mix(vec3(1.0), tiles ? own * 1.5 : own * 1.25, t.tint);
	rough = t.rough;
	tn = t.nxy;
	vec4 d = room_data(q * f + vec2(rid * 3.7, rid * 1.9), gx * f, gy * f, 2.4);
	if (!tiles && look != 25 && look != 26) {

		float th = 0.20 + 0.115 * lv + 0.06 * (1.0 - smoothstep(0.0, 0.5, hy)) + 0.05 * (1.0 - smoothstep(0.0, 0.5, dc));
		th = mix(0.0, th, min(rooms_worn, 1.0));
		float torn = 1.0 - smoothstep(th - 0.012, th + 0.012, d.r);

		float lip = smoothstep(th + 0.004, th + 0.02, d.r) * (1.0 - smoothstep(th + 0.02, th + 0.075, d.r));
		c *= 1.0 + 0.10 * lip;
		float under = (1.0 - smoothstep(th - 0.05, th - 0.005, d.r));
		if (torn > 0.003) {
			RoomTex pl = room_tex(q + vec2(rid * 5.1, 0.3), gx, gy, 23, f);
			vec3 bare = pl.rgb * 1.12 * mix(0.62, 1.0, under);
			c = mix(c, bare, torn);
			rough = mix(rough, pl.rough, torn);
			tn = mix(tn, pl.nxy, torn);
		}
	}
	if (look != 25) {

		float st = (0.12 + 0.10 * lv) * rooms_worn;
		c *= 1.0 - st * smoothstep(0.42, 0.85, d.g);
		c = mix(c, c * vec3(0.93, 0.87, 0.74), 0.55 * rooms_worn * smoothstep(0.55, 0.9, d.g));
		c *= 1.0 - 0.28 * rooms_worn * d.a * (tiles ? 0.0 : 1.0);
		c *= 0.95 + 0.10 * d.b;
		c *= 1.0 - 0.13 * rooms_worn * (1.0 - smoothstep(0.10, 0.42, hy + 0.10 * (d.g - 0.5)));
	}
	if (hy < 0.092 && look != 31 && look != 25) {

		float pr = hy / 0.092;
		vec3 sk = fract(rid * 5.3) < 0.6 ? vec3(0.155, 0.088, 0.052) : vec3(0.40, 0.37, 0.30);
		float chip = step(0.80, d.g * 0.7 + d.b * 0.35);
		c = mix(sk, vec3(0.30, 0.24, 0.17), chip * 0.6) * (0.80 + 0.30 * d.b) * mix(0.82, 1.06, pr);
		c *= 1.0 + 0.45 * smoothstep(0.80, 0.88, pr) - 0.95 * smoothstep(0.93, 0.97, pr);
		rough = 0.48 + 0.3 * chip;
		tn = vec2(0.0, 0.55 * smoothstep(0.72, 0.86, pr));
	}
	tn *= rooms_bump;
	ao = 1.0 - rooms_ao * max(0.42 * (1.0 - smoothstep(0.0, 0.40, hy)), walled ? 0.52 * (1.0 - smoothstep(0.0, 0.42, dc)) : 0.0);
	return c;
}



vec3 room_floor_skin(vec2 p, vec2 gx, vec2 gy, int look, float lv, vec3 paint, float rid, float dw, inout float rough, out vec2 tn,
		out float ao) {

	bool turn = fract(rid * 3.7) < 0.5;
	vec2 q = (turn ? p.yx : p) + vec2(rid * 11.3, fract(rid * 7.7) * 9.1);
	RoomTex t = room_tex(q, turn ? gx.yx : gx, turn ? gy.yx : gy, look - 1, vec2(1.0));
	vec3 hue = paint / max(dot(paint, vec3(0.2126, 0.7152, 0.0722)), 0.03);
	float burnt = 1.0 - smoothstep(0.02, 0.10, dot(paint, vec3(0.2126, 0.7152, 0.0722)));
	vec3 c = mix(vec3(dot(t.rgb, vec3(0.2126, 0.7152, 0.0722))), t.rgb, rooms_floor_sat) * rooms_floor_tone * mix(vec3(1.0), hue, 0.14)
			* (0.90 + 0.22 * fract(rid * 13.0));
	rough = t.rough;
	tn = vec2(t.nxy.x, -t.nxy.y);
	if (turn) {
		tn = tn.yx;
	}

	vec4 d = room_data(p + vec2(rid * 5.0, rid * 3.0), gx, gy, 3.1);
	float edge = 1.0 - smoothstep(0.0, 0.75, dw);
	float dust = smoothstep(0.52, 0.95, d.g * 0.85 + 0.30 * edge + 0.10 * (d.b - 0.5)) * (0.22 + 0.13 * lv) * rooms_worn;
	c *= 0.93 + 0.14 * d.b;
	c *= 1.0 - 0.20 * rooms_worn * smoothstep(0.60, 0.20, d.g) * (1.0 - edge);
	c = mix(c, rooms_dust, dust * (1.0 - 0.85 * burnt));
	rough = clamp(mix(rough, 0.97, dust * 1.6), 0.05, 1.0);
	tn *= (1.0 - 0.6 * dust) * rooms_bump;
	c = mix(c, c * 0.30, burnt);
	ao = 1.0 - rooms_ao * 0.62 * (1.0 - smoothstep(0.0, 0.50, dw));
	return c;
}
