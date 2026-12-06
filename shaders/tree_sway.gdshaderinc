









































global uniform float veh_clock;


global uniform mat4 tree_blast0;
global uniform mat4 tree_blast1;
global uniform mat4 tree_blast2;

global uniform float tree_blast_n;



global uniform mat4 tree_blast_c;

global uniform float tree_blast_live;



global uniform vec4 tree_blast_box;




uniform float tree_top = 0.0;

uniform float tree_sway = 1.0;


const float SWAY_C = 340.0;




const float SWAY_LIFE = 7.0;
const float SWAY_FADE = 2.5;


const float SWAY_FELL = 0.181818;


const float SWAY_LEAN = 0.24;


const float SWAY_FALL = 1.7;




const float SWAY_HZ = 0.8;
const float SWAY_DAMP = 0.17;

const float SWAY_WD = 0.985443;
const float SWAY_NORM1 = 1.2919;


const float SWAY_WHIP = 0.30;
const float SWAY_WHIP_RATIO = 2.7;
const float SWAY_DAMP2 = 0.22;
const float SWAY_NORM2 = 1.39;

const float SWAY_SHIVER_M = 0.18;





vec3 tree_sway_world(vec3 wp, vec3 base, float h_tree, float flex) {
	float rnd = fract(sin(dot(base.xz, vec2(127.1, 311.7))) * 43758.5453);
	float w1 = TAU * SWAY_HZ * sqrt(10.0 / max(h_tree, 2.0)) * (0.86 + 0.28 * rnd);
	float w2 = w1 * SWAY_WHIP_RATIO * (0.9 + 0.2 * fract(rnd * 7.13));
	float ph = dot(wp, vec3(1.9, 1.3, 1.7));
	vec2 lean1 = vec2(0.0);
	vec2 lean2 = vec2(0.0);
	vec3 shiver = vec3(0.0);
	int n = min(int(tree_blast_n + 0.5), 12);
	for (int i = 0; i < n; i++) {
		vec4 s = i < 4 ? tree_blast0[i] : (i < 8 ? tree_blast1[i - 4] : tree_blast2[i - 8]);
		vec2 d = base.xz - s.xy;
		float dist = length(d);
		if (dist >= s.w) {
			continue;
		}
		float slow = tree_blast_c[i / 4][i - (i / 4) * 4];
		float t = veh_clock - s.z - dist * (slow > 0.0 ? slow : 1.0 / SWAY_C);
		if (t <= 0.0 || t >= SWAY_LIFE) {
			continue;
		}
		float fell = s.w * SWAY_FELL;
		float q = clamp((s.w - dist) / max(s.w - fell, 0.01), 0.0, 1.0);
		float amp = SWAY_LEAN * pow(q, SWAY_FALL)
				* (1.0 - smoothstep(SWAY_LIFE - SWAY_FADE, SWAY_LIFE, t));
		vec2 u = dist > 0.01 ? d / dist : vec2(1.0, 0.0);
		lean1 += u * (amp * exp(-SWAY_DAMP * w1 * t) * sin(w1 * SWAY_WD * t) * SWAY_NORM1);
		lean2 += u * (amp * exp(-SWAY_DAMP2 * w2 * t) * sin(w2 * t) * SWAY_NORM2);
		float sh = amp * exp(-1.7 * t);
		shiver += sh * vec3(sin(t * 44.0 + ph), 0.45 * sin(t * 37.0 + ph * 1.3),
				sin(t * 41.0 + ph * 0.7 + 1.9));
	}
	float uh = clamp((wp.y - base.y) / max(h_tree, 0.5), 0.0, 1.3);
	float g1 = uh * uh * (3.0 - uh) * 0.5;
	float g2 = uh * uh * uh;
	vec2 bend = (lean1 * g1 + lean2 * (SWAY_WHIP * g2)) * (h_tree * flex);
	vec3 off = vec3(bend.x, 0.0, bend.y)
			+ shiver * (SWAY_SHIVER_M / SWAY_LEAN * g2 * flex);
	vec3 rel = wp - base;
	float len = length(rel);
	if (len < 0.001) {
		return vec3(0.0);
	}

	return normalize(rel + off) * len - rel;
}





vec3 tree_sway_local(vec3 v, mat4 model) {
	if (tree_top <= 0.0 || veh_clock >= tree_blast_live) {
		return vec3(0.0);
	}
	vec3 base = model[3].xyz;
	if (base.x < tree_blast_box.x || base.z < tree_blast_box.y
			|| base.x > tree_blast_box.z || base.z > tree_blast_box.w) {
		return vec3(0.0);
	}
	float h_tree = tree_top * length(model[1].xyz);
	vec3 wp = (model * vec4(v, 1.0)).xyz;
	return inverse(mat3(model)) * tree_sway_world(wp, base, h_tree, tree_sway);
}










global uniform vec4 tree_breeze;

vec3 tree_breeze_world(vec3 v, vec3 base, float h, float t) {
	if (tree_breeze.x <= 0.0) {
		return vec3(0.0);
	}
	float hf = clamp((v.y - base.y) / max(h, 0.5), 0.0, 1.0);
	float bend = hf * hf * (3.0 - hf) * 0.5;
	vec2 w = tree_breeze.yz;
	float lw = length(w);
	w = lw > 0.001 ? w / lw : vec2(0.82, -0.57);
	float along = dot(base.xz, w) - t * 4.0;
	float across = dot(base.xz, vec2(-w.y, w.x));
	float gust = (0.5 + 0.5 * sin(along * 0.11 + sin(across * 0.05) * 2.0)) * (0.6 + 0.4 * sin(along * 0.037 + 1.3));
	float phase = fract(base.x * 0.137 + base.z * 0.071) * 6.2831853;
	float swing = sin(t * (0.9 + 0.3 * fract(base.x * 0.31)) + phase);



	float swing2 = sin(t * (1.27 + 0.4 * fract(base.z * 0.27)) + phase * 1.7);
	float k = h * tree_breeze.x;
	vec2 d = w * (k * (0.014 + 0.034 * gust + 0.016 * swing * (0.35 + gust))) + vec2(-w.y, w.x) * (k * 0.011 * swing2);
	vec3 o = vec3(d.x, 0.0, d.y) * bend;
	o.y = -0.5 * dot(d, d) / max(h, 0.5) * bend;
	return o;
}
