shader_type spatial;

























render_mode blend_mix, depth_draw_never, cull_back, shadows_disabled, specular_disabled,
		skip_vertex_transform;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;


uniform float far_half = 0.0;

uniform float glow = 0.0;
uniform vec3 glow_color : source_color = vec3(1.0, 0.55, 0.28);



uniform float glow_r = 0.0;


uniform vec3 cloud_color : source_color = vec3(0.95, 0.94, 0.92);
uniform vec3 foot_color : source_color = vec3(0.9, 0.91, 0.93);

uniform float shade_floor = 0.65;


uniform float scatter_g = 0.5;
uniform float forward_share = 0.5;
uniform float sun_gain = 1.0;



uniform float multi_gain = 1.9;

varying vec3 v_normal;
varying float v_multi;






uniform float cam_near = 0.05;


void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	bool ortho_v = PROJECTION_MATRIX[3][3] > 0.5;
	if (ortho_v) {
		v.z = min(v.z, -(cam_near + 0.25));
	}
	VERTEX = v.xyz;
	NORMAL = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}


#include "res://shaders/shock_cloud.gdshaderinc"


void fragment() {
	bool ortho = PROJECTION_MATRIX[3][3] > 0.5;
	vec3 rd_view = ortho ? vec3(0.0, 0.0, -1.0) : normalize(VERTEX);
	vec3 ro = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 rd = normalize((INV_VIEW_MATRIX * vec4(rd_view, 0.0)).xyz);


	vec3 o = ro - centre;
	float rmax = front * (1.0 + lobes) + edge;
	float b = dot(o, rd);
	float c = dot(o, o) - rmax * rmax;
	float h = b * b - c;
	if (h <= 0.0) {
		discard;
	}
	h = sqrt(h);
	float s0 = max(-b - h, 0.0);
	float s1 = -b + h;


	float depth = texture(depth_tex, SCREEN_UV).x;
	vec4 scene = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	scene.xyz /= scene.w;
	float s_scene = ortho ? (VERTEX.z - scene.z) : length(scene.xyz) - length(VERTEX);
	s1 = min(s1, s_scene);


	if (surge > 0.5 && abs(rd.y) > 1e-4) {
		float sa = (-2.0 - o.y) / rd.y;
		float sb = (surge_h * 5.0 - o.y) / rd.y;
		s0 = max(s0, min(sa, sb));
		s1 = min(s1, max(sa, sb));
	}


	float s_mid = -b;
	if (far_half < 0.5) {
		s1 = min(s1, s_mid);
	} else {
		s0 = max(s0, s_mid);
	}
	if (s1 <= s0) {
		discard;
	}


	float rin = max(front * (1.0 - lobes) - width * 4.5, 0.0);
	float ci = dot(o, o) - rin * rin;
	float hi = b * b - ci;
	float a0 = s0;
	float a1 = s1;
	if (hi > 0.0 && rin > 0.0) {
		hi = sqrt(hi);
		float e0 = -b - hi;
		float e1 = -b + hi;
		if (far_half < 0.5) {
			a1 = min(a1, max(e0, s0));
		} else {
			a0 = max(a0, min(e1, s1));
		}
	}
	float len = a1 - a0;
	if (len <= 0.0) {
		discard;
	}





	float step_m = max(0.55, front * 0.03);

	if (surge > 0.5) {
		step_m = max(step_m, surge_h * 0.6);
	}
	int steps = int(clamp(ceil(len / step_m), 4.0, 22.0));
	float ds = len / float(steps);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float trans = 1.0;
	vec3 n_acc = vec3(0.0);
	float w_acc = 0.0;
	float foot_acc = 0.0;
	float clump_acc = 0.0;
	float glow_acc = 0.0;
	for (int i = 0; i < steps; i++) {
		float s = a0 + (float(i) + jitter) * ds;
		vec3 q = o + rd * s;
		vec3 dir;
		float fl;
		float sigma = shell_density(q, dir, fl);
		if (sigma <= 0.0) {
			continue;
		}
		float a = 1.0 - exp(-sigma * ds);
		float w = trans * a;
		n_acc += dir * w;
		w_acc += w;
		foot_acc += w * (1.0 - smoothstep(0.0, 0.3, dir.y));


		clump_acc += w * fl;

		float gr = glow_r > 0.0 ? glow_r : fire_r;
		float rr = max(length(q), gr);
		glow_acc += w * (gr * gr) / (rr * rr);
		trans *= 1.0 - a;
		if (trans < 0.02) {
			break;
		}
	}
	float alpha = 1.0 - trans;
	if (alpha < 0.002) {
		discard;
	}
	vec3 n_world = w_acc > 0.0 ? normalize(n_acc) : vec3(0.0, 1.0, 0.0);
	v_normal = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	NORMAL = v_normal;
	float foot_k = w_acc > 0.0 ? foot_acc / w_acc : 0.0;
	float clump = w_acc > 0.0 ? clump_acc / w_acc : 0.5;
	ALBEDO = mix(cloud_color, foot_color, foot_k) * mix(0.82, 1.12, smoothstep(0.3, 0.75, clump));
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	EMISSION = glow_color * glow * (w_acc > 0.0 ? glow_acc / w_acc : 0.0);
	ALPHA = clamp(alpha, 0.0, 0.97);
	v_multi = mix(1.0, multi_gain, alpha);
}


void light() {



	float cos_l = dot(v_normal, LIGHT);
	float through = mix(1.0, shade_floor, smoothstep(0.15, -0.45, cos_l));






	float mu = dot(-LIGHT, VIEW);
	float g = scatter_g;
	float hg = (1.0 - g * g) / (4.0 * PI * pow(max(1.0 + g * g - 2.0 * g * mu, 1e-4), 1.5));
	float phase = mix(1.0 / (4.0 * PI), hg, forward_share);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * through * phase * sun_gain * v_multi;
}
