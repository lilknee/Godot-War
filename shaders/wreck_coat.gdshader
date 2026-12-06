shader_type spatial;










render_mode blend_mix, depth_draw_never, cull_back;

uniform vec3 soot : source_color = vec3(0.050, 0.044, 0.040);
uniform vec3 rust : source_color = vec3(0.300, 0.150, 0.075);
uniform vec3 ash : source_color = vec3(0.330, 0.310, 0.290);

uniform float burnt : hint_range(0.0, 1.0) = 0.9;
uniform float rust_amount : hint_range(0.0, 1.0) = 0.45;
uniform float stain_m = 0.55;



uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.86, 0.88, 0.92);
uniform float snow_up_lo : hint_range(0.0, 1.0) = 0.72;
uniform float snow_up_hi : hint_range(0.0, 1.0) = 0.95;
uniform float snow_patch_m = 0.45;
uniform float snow_amount : hint_range(0.0, 1.0) = 0.42;

varying vec3 w_pos;
varying vec3 w_nrm;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float vnoise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash3(i), hash3(i + vec3(1.0, 0.0, 0.0)), f.x),
			mix(hash3(i + vec3(0.0, 1.0, 0.0)), hash3(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0.0, 0.0, 1.0)), hash3(i + vec3(1.0, 0.0, 1.0)), f.x),
			mix(hash3(i + vec3(0.0, 1.0, 1.0)), hash3(i + vec3(1.0, 1.0, 1.0)), f.x), f.y),
		f.z);
}

void fragment() {
	float n1 = vnoise(w_pos / stain_m);
	float n2 = vnoise(w_pos / (stain_m * 0.22) + 17.0);


	float runs = vnoise(vec3(w_pos.x * 3.1, w_pos.y * 0.45, w_pos.z * 3.1) + 5.0);
	float r = smoothstep(0.42, 0.78, (n1 * 0.7 + n2 * 0.3) * 0.6 + runs * 0.4) * rust_amount;
	vec3 c = mix(soot, rust, r);
	c = mix(c, ash, smoothstep(0.62, 0.92, n2) * 0.45);
	float a = burnt * mix(0.82, 1.0, n1);



	float up = smoothstep(snow_up_lo, snow_up_hi, w_nrm.y);
	float drift = vnoise(w_pos / snow_patch_m + 31.0) * 0.75 + n2 * 0.25;
	float s = snow * up
		* smoothstep(1.0 - snow_amount, 1.0 - snow_amount + 0.22, drift + up * 0.2);
	c = mix(c, snow_tint, s);

	ALBEDO = c;
	ALPHA = mix(a, 1.0, s);
	ROUGHNESS = mix(0.92, 0.75, s);
	METALLIC = 0.0;
}
