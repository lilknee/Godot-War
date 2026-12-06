


























#ifndef BLOOD_SPLAT_INC
#define BLOOD_SPLAT_INC

global uniform float veh_clock;


uniform sampler2DArray splats : filter_linear_mipmap, repeat_disable, hint_default_black;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float t_run = 24.0;

uniform int wall_layers = 12;

uniform vec4 bounds[16];



uniform vec3 absorb_wet = vec3(1.45, 5.0, 5.4);
uniform vec3 absorb_dry = vec3(1.95, 3.7, 4.5);

uniform float shade_range : hint_range(0.0, 1.0) = 0.30;

uniform float dry_s = 210.0;
uniform float depth_gain : hint_range(0.2, 4.0) = 1.7;

uniform float crisp : hint_range(0.3, 1.0) = 0.68;

uniform float fade_s = 2.5;

const float LAYER_PX = 512.0;

varying flat vec3 v_c;
varying flat vec3 v_u;
varying flat vec3 v_v;
varying flat vec3 v_n;
varying flat vec3 v_nv;
varying flat vec4 v_a;
varying flat vec4 v_clip;
varying flat vec4 v_m;
varying flat float v_lod;


float depth_of(float k) {
	return k < 0.5 ? 0.05 : (k < 1.5 ? 0.075 : 0.12);
}

void vertex() {
	vec3 u = MODEL_MATRIX[0].xyz;
	vec3 v = MODEL_MATRIX[1].xyz;
	vec3 z = MODEL_MATRIX[2].xyz;
	float zl = max(length(z), 1e-5);
	vec3 n = z / zl;
	float code = COLOR.r;
	float dk = floor((code + 0.5) / 64.0);
	code -= dk * 64.0;
	float turned = floor((code + 0.5) / 32.0);
	float layer = floor(code - turned * 32.0 + 0.5);
	float hd = depth_of(dk);
	vec3 c = MODEL_MATRIX[3].xyz;
	vec4 bx = bounds[int(layer)];
	if (turned > 0.5) {
		bx = layer > float(wall_layers) - 0.5 ? vec4(bx.x, 1.0 - bx.w, bx.z, 1.0 - bx.y) : vec4(1.0 - bx.z, bx.y, 1.0 - bx.x, bx.w);
	}
	vec2 at = mix(bx.xy, bx.zw, VERTEX.xy + 0.5) - 0.5;
	vec3 w = c + u * at.x + v * at.y + n * (VERTEX.z * 2.0 * hd);
	float lu = max(length(u), 1e-4);
	float lv = max(length(v), 1e-4);
	float age = veh_clock - (zl - 1.0);
	float strength = COLOR.g;
	if (COLOR.a > 0.0) {
		strength *= 1.0 - smoothstep(0.0, fade_s, veh_clock - COLOR.a);
	}
	v_c = c;
	v_u = u / (lu * lu);
	v_v = v / (lv * lv);
	v_n = n;
	v_nv = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	v_a = vec4(layer, strength, COLOR.b, age);
	v_clip = INSTANCE_CUSTOM;
	v_m = vec4(turned, hd, lu, lv);



	vec2 us = (VIEW_MATRIX * vec4(u, 0.0)).xy;
	vec2 vs = (VIEW_MATRIX * vec4(v, 0.0)).xy;
	float det = us.x * vs.y - us.y * vs.x;
	float far_by = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : max(-(VIEW_MATRIX * vec4(c, 1.0)).z, 0.1);
	float ppm = abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * 0.5 / far_by;
	float inv = 1.0 / max(abs(det) * ppm, 1e-6);
	float per_px = max(length(vec2(vs.y, us.y)), length(vec2(vs.x, us.x))) * inv;
	v_lod = log2(max(per_px * LAYER_PX * crisp, 1e-4));
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = v_nv;
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);

	float toward = PROJECTION_MATRIX[3][3] > 0.5 ? v_nv.z : dot(v_nv, -(VIEW_MATRIX * vec4(c, 1.0)).xyz);
	if (age < 0.0 || strength <= 0.001 || toward <= 0.0) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}



float blood_depth(vec2 scr, vec3 at, mat4 ip, mat4 iv, out vec3 p, out float dry) {
	float d = textureLod(depth_tex, scr, 0.0).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	d = d * 2.0 - 1.0;
#endif
	if (abs(ip[2][3]) < 1e-6) {

		p = vec3(at.xy, ip[2][2] * d + ip[3][2]);
	} else {
		vec4 vp = ip * vec4(scr * 2.0 - 1.0, d, 1.0);
		p = vp.xyz / vp.w;
	}
	dry = 0.0;
	vec3 gn = cross(dFdx(p), dFdy(p));
	gn /= max(length(gn), 1e-12);
	vec3 q = (iv * vec4(p, 1.0)).xyz - v_c;
	vec2 uv = vec2(dot(q, v_u), dot(q, v_v)) + 0.5;

	float face = abs(dot(gn, v_nv));
	float z = abs(dot(q, v_n)) / v_m.y;
	vec2 in_uv = step(vec2(0.0), uv) * step(uv, vec2(1.0));
	float here = in_uv.x * in_uv.y * (1.0 - smoothstep(0.75, 1.0, z)) * smoothstep(0.62, 0.80, face);
	bool on_floor = v_a.x > float(wall_layers) - 0.5;
	float age = v_a.w;
	if (on_floor) {

		vec2 wn = vec2(cos(v_clip.x), sin(v_clip.x));
		here *= smoothstep(v_clip.y - 0.005, v_clip.y + 0.02, dot(q.xz, wn));
		float across = dot(q, v_v) * v_m.w;
		here *= smoothstep(v_clip.z - 0.02, v_clip.z + 0.02, across) * (1.0 - smoothstep(v_clip.w - 0.02, v_clip.w + 0.02, across));

		here *= smoothstep(0.0, 0.06, age - 0.16 * max(uv.x - 0.2, 0.0));
	} else {
		here *= smoothstep(0.0, 0.05, age);
	}
	if (here <= 0.002) {
		return 0.0;
	}
	vec2 tv = v_m.x > 0.5 ? (on_floor ? vec2(uv.x, 1.0 - uv.y) : vec2(1.0 - uv.x, uv.y)) : uv;
	vec3 t = textureLod(splats, vec3(tv, v_a.x), v_lod).rgb;

	float since = age - t.g * t_run;
	float ran = t.b * smoothstep(0.0, 0.30, since);
	float head = ran * (1.0 - smoothstep(0.15, 0.9, since)) * 0.35;
	float amount = 1.0 - (1.0 - t.r) * (1.0 - ran);
	amount = clamp(amount + head * (1.0 - amount), 0.0, 1.0);
	dry = smoothstep(0.15, 1.0, (age - 40.0 * amount) / max(dry_s, 1.0));


	return amount * depth_gain * here * v_a.y;
}


vec3 blood_through(float a, float dry) {
	return exp(-mix(absorb_wet, absorb_dry, dry) * (1.0 + shade_range * (v_a.z * 2.0 - 1.0)) * a);
}

#endif
