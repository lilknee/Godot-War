



shader_type spatial;
render_mode world_vertex_coords, cull_back, diffuse_burley, specular_disabled;

global uniform float veh_clock;


uniform float life = 2.6;

const float G = 9.8;
const float GROUND_LO = -16.0;
const float GROUND_SPAN = 128.0;

varying vec3 v_col;

void vertex() {
	float t = veh_clock - INSTANCE_CUSTOM.w;
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 vel = INSTANCE_CUSTOM.xyz;
	float gy = COLOR.a * GROUND_SPAN + GROUND_LO;
	float h = max(o.y - gy, 0.0);
	float land = (vel.y + sqrt(max(vel.y * vel.y + 2.0 * G * h, 0.0))) / G;
	float tf = min(t, land);
	vec3 p = vec3(vel.x * tf, vel.y * tf - 0.5 * G * tf * tf, vel.z * tf);

	float spin = tf * (5.0 + fract(o.x * 13.7) * 8.0);
	vec3 r = VERTEX - o;
	float c = cos(spin);
	float s = sin(spin);
	vec3 q = vec3(r.x * c - r.y * s, r.x * s + r.y * c, r.z);
	vec3 n = vec3(NORMAL.x * c - NORMAL.y * s, NORMAL.x * s + NORMAL.y * c, NORMAL.z);

	float fade = 1.0 - smoothstep(max(land, life - 1.0), life, t);
	if (t < 0.0 || t >= life) {
		VERTEX = vec3(0.0, -2000.0, 0.0);
	} else {
		VERTEX = o + p + q * fade;
		NORMAL = n;
	}

	v_col = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2));
}

void fragment() {
	ALBEDO = v_col;
	ROUGHNESS = 1.0;
}
