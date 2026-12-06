shader_type spatial;













render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normals : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;



instance uniform float burn : hint_range(0.0, 1.0) = 0.55;

uniform float patch_m = 3.2;
uniform vec3 soot : source_color = vec3(0.035, 0.032, 0.03);
uniform vec3 inside : source_color = vec3(0.022, 0.02, 0.018);

uniform vec3 ember_col : source_color = vec3(1.0, 0.36, 0.08);
instance uniform float ember = 0.0;
uniform float fx_clock = 0.0;

varying vec3 v_world;
varying float v_tear;

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.11, 0.17, 0.13));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), u.x),
			mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), u.x), u.y),
		mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), u.x),
			mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), u.x), u.y), u.z);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_tear = COLOR.r;
}

void fragment() {
	vec3 base = texture(paint, UV).rgb;
	vec3 q = v_world / max(patch_m, 0.1);
	float n = noise3(q) * 0.62 + noise3(q * 2.7 + 7.3) * 0.28 + noise3(q * 8.1) * 0.10;

	float near_break = smoothstep(0.0, 0.85, v_tear);
	float cover = clamp(burn + near_break * 0.8, 0.0, 1.0);
	float sooted = smoothstep(1.0 - cover - 0.12, 1.0 - cover + 0.12, n);

	vec3 c = mix(base * vec3(0.62, 0.60, 0.58), soot, sooted);
	float rough = mix(0.62, 0.96, sooted);
	float metal = mix(0.22, 0.0, sooted);
	vec3 nm = texture(normals, UV).rgb;
	if (!FRONT_FACING) {
		c = inside;
		rough = 1.0;
		metal = 0.0;
		nm = vec3(0.5, 0.5, 1.0);
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	METALLIC = metal;
	NORMAL_MAP = nm;



	float specks = noise3(v_world * 1.9 + 3.1);
	float glow = smoothstep(0.82, 1.0, v_tear) * smoothstep(0.58, 0.9, specks);
	float breathe = 0.7 + 0.3 * sin(fx_clock * 2.3 + n * 17.0);
	EMISSION = ember_col * (glow * ember * breathe * 2.2);
}
