shader_type spatial;













render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform, depth_draw_opaque;

global uniform float veh_clock;

uniform vec3 hour_sun = vec3(1.0);
uniform vec3 hour_shade = vec3(1.0);
const float G = 9.81;
uniform float least_px : hint_range(0.5, 4.0) = 1.25;

varying flat vec3 v_col;
varying flat float v_seed;
varying flat float v_fade;

float h11(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

void vertex() {
	float id = UV2.x;
	float seed = MODEL_MATRIX[2].z;
	float birth = MODEL_MATRIX[1].z;
	float t = veh_clock - birth;
	VERTEX = vec3(0.0);
	POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	v_col = vec3(0.0);
	v_seed = 0.0;
	v_fade = 0.0;

	if (t >= 0.0 && t < 8.0 && id < MODEL_MATRIX[2].y * 24.0) {
		float s0 = seed * 13.7 + id * 7.31;
		float r1 = h11(s0 + 1.0), r2 = h11(s0 + 2.0), r3 = h11(s0 + 3.0), r4 = h11(s0 + 4.0), r5 = h11(s0 + 5.0), r6 = h11(s0 + 6.0);
		vec3 ax = MODEL_MATRIX[0].xyz;
		float vmax = length(ax);
		vec3 dir0 = ax / max(vmax, 1e-4);
		vec3 a1 = normalize(cross(dir0, abs(dir0.y) < 0.95 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
		vec3 a2 = cross(dir0, a1);
		float ang = r1 * 6.2831853;
		float wide = MODEL_MATRIX[1].x * sqrt(r2);
		vec3 dir = normalize(dir0 + (a1 * cos(ang) + a2 * sin(ang)) * tan(min(wide, 1.3)));
		float big = pow(r3, 1.8);
		float speed = vmax * mix(0.28, 1.0, r4 * r4);
		vec3 v0 = dir * speed;
		float k = mix(0.5, 1.4, r5);

		float fl = MODEL_MATRIX[1].y;
		float tl = (v0.y + sqrt(max(v0.y * v0.y - 2.0 * G * fl, 0.0))) / G;
		tl = max(tl, 0.04);
		for (int i = 0; i < 3; i++) {
			float e0 = exp(-k * tl);
			float y = (v0.y + G / k) * (1.0 - e0) / k - G * tl / k - fl;
			float vy = v0.y * e0 - G / k * (1.0 - e0);
			tl -= y / min(vy, -0.15);
			tl = clamp(tl, 0.04, 3.0);
		}
		float life = tl + mix(1.6, 4.6, r6);
		if (t < life) {
			float tf = min(t, tl);
			float e = exp(-k * tf);
			vec3 p = MODEL_MATRIX[3].xyz + v0 * (1.0 - e) / k;
			p.y += (G / k) * (1.0 - e) / k - G * tf / k;
			vec3 v = v0 * e;
			v.y -= G / k * (1.0 - e);
			if (t > tl) {
				v = vec3(0.0);
				p.y = MODEL_MATRIX[3].y + fl + 0.012;
			}
			vec3 c = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
			vec2 vv = (VIEW_MATRIX * vec4(v, 0.0)).xy;
			float px = 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
			if (PROJECTION_MATRIX[3][3] < 0.5) {
				px *= max(-c.z, 0.1);
			}
			float w = max(MODEL_MATRIX[2].x * mix(0.24, 1.0, big), least_px * px);
			float sp = length(vv);
			vec2 al = sp > 0.05 ? vv / sp : vec2(1.0, 0.0);
			float len = w + sp * 0.011;
			vec2 q = UV - 0.5;
			vec2 off = al * q.x * len + vec2(-al.y, al.x) * q.y * w * (t > tl ? 0.7 : 1.0);
			VERTEX = c + vec3(off, 0.02);
			POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
			float shade = mix(0.75, 1.2, h11(s0 + 8.0)) * INSTANCE_CUSTOM.a;
			v_col = (h11(s0 + 9.0) < COLOR.a ? INSTANCE_CUSTOM.rgb : COLOR.rgb) * shade * (INSTANCE_CUSTOM.a < 0.9 ? hour_shade : hour_sun);
			v_seed = h11(s0 + 10.0);
			v_fade = clamp((life - t) / 0.8, 0.0, 1.0);
		}
	}
}

void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float a = atan(q.y, q.x);
	float r = 0.78 + 0.16 * sin(a * 3.0 + v_seed * 31.0) + 0.10 * sin(a * 5.0 + v_seed * 77.0);
	if (length(q) > r * (0.45 + 0.55 * v_fade)) {
		discard;
	}
	float lit = 0.72 + 0.5 * clamp(-q.x * 0.5 - q.y * 0.6, -0.5, 0.6);
	ALBEDO = v_col * lit;
}
