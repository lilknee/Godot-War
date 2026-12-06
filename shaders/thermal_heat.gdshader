shader_type spatial;












render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;


instance uniform float heat_scale = 1.0;


uniform sampler2D alpha_tex : hint_default_white, filter_linear_mipmap;
uniform bool use_alpha = false;
uniform float alpha_cut = 0.5;
uniform float suit_heat = 1.0;

uniform float fade_far = 650.0;

varying float v_h;
varying vec3 v_world;

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise3(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x),
			mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x),
			mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world = w;

	v_h = w.y - NODE_POSITION_WORLD.y;
}

void fragment() {
	if (use_alpha && texture(alpha_tex, UV).a < alpha_cut) {
		discard;
	}

	float head = smoothstep(1.32, 1.58, v_h) * (1.0 - smoothstep(1.95, 2.2, v_h));

	float n = noise3(v_world * 3.4) * 0.65 + noise3(v_world * 8.1) * 0.35;
	float trunk = smoothstep(0.82, 1.05, v_h) * (1.0 - smoothstep(1.35, 1.5, v_h));
	float core = max(head * 0.95, smoothstep(0.58, 0.78, n) * mix(0.35, 0.8, trunk));

	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	core *= mix(0.45, 1.0, facing) * heat_scale * suit_heat;
	float range = length(v_world - CAMERA_POSITION_WORLD);
	float k = mix(1.0, 0.72, clamp(range / fade_far, 0.0, 1.0))
		* mix(0.82, 1.0, facing) * mix(0.62, 1.0, heat_scale) * mix(0.7, 1.0, suit_heat);
	ALBEDO = vec3(core * k, 0.0, k);
	ALPHA = 1.0;
}
