shader_type spatial;





































render_mode blend_mul, unshaded, cull_front, depth_draw_never, depth_test_disabled,
		shadows_disabled, fog_disabled;


#define SLOTS 24

#define ROWS 6



#define WALL 0.005

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;


uniform sampler2D sheets[SLOTS] : filter_linear, repeat_disable;

uniform int live = 0;









uniform vec4 slot_data[144];


uniform float reach_y = 6.0;
uniform float reach_fade = 0.0;





instance uniform int slot = 0;
instance uniform int near = 0;



varying flat vec4 m_x;
varying flat vec4 m_y;
varying flat vec4 m_z;
varying flat vec4 m_w;

void vertex() {
	mat4 m = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX;
	m_x = m[0];
	m_y = m[1];
	m_z = m[2];
	m_w = m[3];
}



bool through(int s, vec3 ro, vec3 inv) {
	vec4 box = slot_data[s * ROWS];
	float gy = slot_data[s * ROWS + 3].w;
	vec3 t0 = (vec3(box.x, gy - reach_y, box.y) + WALL - ro) * inv;
	vec3 t1 = (vec3(box.z, gy + reach_y, box.w) - WALL - ro) * inv;
	vec3 tn = min(t0, t1);
	vec3 tf = max(t0, t1);
	return max(max(tn.x, tn.y), tn.z) <= min(min(tf.x, tf.y), tf.z);
}




void lay(int s, vec3 w, inout float sun, inout vec3 shade_sum, inout float taken,
		inout float sky, inout float sky_most) {
	int o = s * ROWS;
	vec4 rect = slot_data[o + 1];
	vec4 xf = slot_data[o + 2];
	vec4 ax = slot_data[o + 3];
	float dy = w.y - ax.w;
	float deck = 1.0 - step(reach_y, abs(dy));
	vec2 v = w.xz - xf.xy;
	v = vec2(v.x * xf.z - v.y * xf.w, v.x * xf.w + v.y * xf.z);
	v += ax.xy * (max(dot(v, ax.xy), 0.0) * ax.z);
	vec2 uv = (xf.xy + v - rect.xy) * rect.zw;
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0) * deck;
	if (reach_fade > 0.0) {
		inside *= 1.0 - smoothstep(reach_fade * 0.3, reach_fade, dy);
	}
	vec4 sh = slot_data[o + 5];
	vec2 uv_r = (w.xz - rect.xy) * rect.zw;
	bool in_r = sh.w > 0.001 && uv_r.x >= 0.0 && uv_r.x <= 1.0 && uv_r.y >= 0.0 && uv_r.y <= 1.0;
	if (inside < 0.5 && !in_r) {
		return;
	}


	vec4 cf = slot_data[o + 4];
	vec2 ig = 1.0 / cf.zw;
	float n = cf.z * cf.w;
	float k = clamp(cf.x, 0.0, n - 1.0);
	float k0 = floor(k);
	float k1 = min(k0 + 1.0, n - 1.0);
	float r0 = floor(k0 * ig.x + 0.001);
	float r1 = floor(k1 * ig.x + 0.001);
	vec2 c0 = vec2(k0 - cf.z * r0, r0);
	vec2 c1 = vec2(k1 - cf.z * r1, r1);
	float f = k - k0;
	if (inside > 0.0) {
		vec2 u = clamp(uv, vec2(0.002), vec2(0.998));
		float sv = mix(textureLod(sheets[s], (u + c0) * ig, 0.0).r,
				textureLod(sheets[s], (u + c1) * ig, 0.0).r, f);
		vec2 edge = min(uv, 1.0 - uv);
		float feather = smoothstep(0.0, 0.03, min(edge.x, edge.y));
		float a = clamp(sv * cf.y * feather * inside, 0.0, 1.0);
		sun *= 1.0 - a;
		shade_sum += sh.rgb * a;
		taken += a;
	}
	if (in_r && deck > 0.0) {
		vec2 u = clamp(uv_r, vec2(0.002), vec2(0.998));
		float g = mix(textureLod(sheets[s], (u + c0) * ig, 0.0).g,
				textureLod(sheets[s], (u + c1) * ig, 0.0).g, f);
		vec2 e_g = min(uv_r, 1.0 - uv_r);
		float f_g = smoothstep(0.0, 0.03, min(e_g.x, e_g.y));
		float hid = clamp(g * sh.w * cf.y * f_g, 0.0, 1.0);
		sky *= 1.0 - clamp(hid / sh.w, 0.0, 1.0);
		sky_most = max(sky_most, sh.w);
	}
}

void fragment() {
	vec2 ndc = SCREEN_UV * 2.0 - 1.0;
	vec4 hf = m_x * ndc.x + m_y * ndc.y + m_w;



	float sun = 1.0;
	vec3 shade_sum = vec3(0.0);
	float taken = 0.0;
	float sky = 1.0;
	float sky_most = 0.0;
	int others = near & live & ~(1 << slot);
	if (others == 0) {


		float d = texture(depth_tex, SCREEN_UV).x;
		vec4 hv = hf + m_z * d;
		lay(slot, hv.xyz / hv.w, sun, shade_sum, taken, sky, sky_most);
	} else {




		vec4 hn = hf + m_z;
		vec3 ro = hf.xyz / hf.w;
		vec3 rd = hn.xyz / hn.w - ro;
		vec3 inv = 1.0 / vec3(abs(rd.x) < 1e-7 ? 1e-7 : rd.x, abs(rd.y) < 1e-7 ? 1e-7 : rd.y,
				abs(rd.z) < 1e-7 ? 1e-7 : rd.z);

		int lower = others & ((1 << slot) - 1);
		while (lower != 0) {
			int s = findLSB(lower);
			lower &= lower - 1;
			if (through(s, ro, inv)) {
				discard;
			}
		}
		if (!through(slot, ro, inv)) {
			discard;
		}


		float d = texture(depth_tex, SCREEN_UV).x;
		vec4 hv = hf + m_z * d;
		vec3 w = hv.xyz / hv.w;
		lay(slot, w, sun, shade_sum, taken, sky, sky_most);
		int higher = others & ~((1 << (slot + 1)) - 1);
		while (higher != 0) {
			int s = findLSB(higher);
			higher &= higher - 1;
			if (through(s, ro, inv)) {
				lay(s, w, sun, shade_sum, taken, sky, sky_most);
			}
		}
	}


	vec3 shade = taken > 1e-5 ? shade_sum / taken : vec3(1.0);
	vec3 mul = mix(vec3(1.0), shade, 1.0 - sun);
	mul *= 1.0 - clamp(sky_most * (1.0 - sky), 0.0, 1.0) * 0.6;

	if (mul.r >= 0.999 && mul.g >= 0.999 && mul.b >= 0.999) {
		discard;
	}
	ALBEDO = mul;
}
