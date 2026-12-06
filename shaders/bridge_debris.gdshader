shader_type spatial;




























render_mode skip_vertex_transform, cull_back, depth_draw_opaque,
	diffuse_burley, specular_schlick_ggx;



uniform float fx_clock = 0.0;
instance uniform float t_base = 0.0;
uniform vec3 albedo : source_color = vec3(0.52, 0.49, 0.44);

uniform vec3 fresh : source_color = vec3(0.64, 0.60, 0.53);
uniform float fresh_share : hint_range(0.0, 1.0) = 0.3;
uniform float roughness : hint_range(0.0, 1.0) = 0.92;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform float water_y = -2.25;
uniform float gravity = 9.8;


uniform float drag = 3.4;
uniform float sink = 1.35;
uniform float spin_drag = 2.6;
uniform float linger = 38.0;
uniform float fade = 3.5;

varying float v_fade;
varying vec3 v_obj;
varying vec3 v_onorm;
varying float v_tone;


mat3 rot(vec3 n, float a) {
	float c = cos(a);
	float s = sin(a);
	float t = 1.0 - c;
	return mat3(
		vec3(t * n.x * n.x + c, t * n.x * n.y + s * n.z, t * n.x * n.z - s * n.y),
		vec3(t * n.x * n.y - s * n.z, t * n.y * n.y + c, t * n.y * n.z + s * n.x),
		vec3(t * n.x * n.z + s * n.y, t * n.y * n.z - s * n.x, t * n.z * n.z + c));
}


float hash3(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.11, 0.17, 0.13));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}


float vnoise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x),
			mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x),
			mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}


void vertex() {
	vec3 mv = VERTEX;
	vec3 mn = NORMAL;
	mat3 b0 = mat3(MODEL_MATRIX[0].xyz, MODEL_MATRIX[1].xyz, MODEL_MATRIX[2].xyz);
	vec3 p0 = MODEL_MATRIX[3].xyz;
	vec3 v0 = INSTANCE_CUSTOM.xyz;
	float t = max(fx_clock - t_base - INSTANCE_CUSTOM.w, 0.0);
	vec3 spin = COLOR.xyz;
	float y_rest = COLOR.w;
	float rate = length(spin);
	vec3 axis = rate > 1e-4 ? spin / rate : vec3(0.0, 1.0, 0.0);


	float stop_y = max(y_rest, water_y);
	float drop = max(p0.y - stop_y, 0.0);
	float tf = (v0.y + sqrt(v0.y * v0.y + 2.0 * gravity * drop)) / gravity;
	float ta = min(t, tf);
	vec3 p = p0 + v0 * ta;
	p.y -= 0.5 * gravity * ta * ta;
	float ang = rate * ta;
	if (t > tf) {
		p.y = stop_y;
		if (y_rest < water_y) {


			float tau = t - tf;
			vec3 vw = vec3(v0.x, v0.y - gravity * tf, v0.z);
			float e = exp(-drag * tau);
			p += vec3(vw.x, vw.y + sink, vw.z) * ((1.0 - e) / drag);
			p.y -= sink * tau;
			p.y = max(p.y, y_rest);
			ang += rate * (1.0 - exp(-spin_drag * tau)) / spin_drag;
		}
	}
	mat3 r = rot(axis, ang);
	vec3 wv = p + r * (b0 * mv);
	vec3 wn = normalize(r * (inverse(transpose(b0)) * mn));
	VERTEX = (VIEW_MATRIX * vec4(wv, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	v_fade = clamp((t - linger) / fade, 0.0, 1.0);
	v_obj = b0 * mv + p0 * 0.37;
	v_onorm = mn;
	v_tone = fract(sin(float(INSTANCE_ID) * 12.9898 + p0.x * 0.731) * 43758.5453);
}


void fragment() {
	if (v_fade > 0.0 && hash3(floor(v_obj * 24.0)) < v_fade) {
		discard;
	}
	float g = vnoise(v_obj * 4.5) * 0.6 + vnoise(v_obj * 13.0) * 0.4;

	float face = hash3(floor(v_onorm * 2.5 + 3.0) + vec3(v_tone * 7.0));
	vec3 col = mix(albedo, fresh, step(1.0 - fresh_share, face));
	col *= 0.80 + 0.30 * v_tone + 0.24 * (g - 0.5);
	ALBEDO = col;
	ROUGHNESS = roughness;
	METALLIC = metallic;
}
