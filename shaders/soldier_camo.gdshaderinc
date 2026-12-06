
















































uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool use_normal = true;
uniform float normal_depth : hint_range(0.0, 3.0) = 0.9;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.86;
uniform float specular_val : hint_range(0.0, 1.0) = 0.32;






uniform vec3 camo_base : source_color = vec3(0.40, 0.30, 0.19);
uniform vec3 camo_blotch : source_color = vec3(0.24, 0.29, 0.16);
uniform vec3 camo_dark : source_color = vec3(0.17, 0.13, 0.09);
uniform vec3 camo_light : source_color = vec3(0.56, 0.47, 0.31);





uniform vec3 gear_tint : source_color = vec3(0.22, 0.19, 0.13);




uniform float cloth_sat_lo : hint_range(0.0, 1.0) = 0.30;
uniform float cloth_sat_hi : hint_range(0.0, 1.0) = 0.55;
uniform float cloth_blue : hint_range(0.0, 0.5) = 0.045;




uniform float cloth_level : hint_range(0.001, 1.0) = 0.135;
uniform float gear_level : hint_range(0.001, 1.0) = 0.013;


uniform float gear_lift : hint_range(0.0, 0.2) = 0.012;






uniform float gear_clip : hint_range(0.01, 2.0) = 0.09;

uniform float detail : hint_range(0.0, 1.5) = 1.0;



uniform float camo_scale : hint_range(1.0, 40.0) = 9.0;



uniform float camo_warp : hint_range(0.0, 1.0) = 0.42;





























uniform float ambient_reject : hint_range(0.0, 1.0) = 0.0;









uniform float edge_dark : hint_range(0.0, 1.0) = 0.0;

uniform float edge_width : hint_range(1.0, 10.0) = 3.0;

const vec3 CAMO_COVER = vec3(0.30, 0.19, 0.11);














#ifdef CAMO_SHARED
uniform float camo_offset = 0.0;
#else
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
uniform float camo_offset = 0.0;
#else
instance uniform float camo_offset = 0.0;
#endif
#endif


float _hash(vec2 p) {



	p = fract(p * vec2(0.3183099, 0.3678794));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y * 95.4337);
}


float _value(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(_hash(i), _hash(i + vec2(1.0, 0.0)), u.x),
			mix(_hash(i + vec2(0.0, 1.0)), _hash(i + vec2(1.0, 1.0)), u.x), u.y);
}


float _fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * _value(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v * 1.0666;
}





float _edge(float v, float t) {
	float w = fwidth(v) * 0.85 + 0.006;
	return smoothstep(t - w, t + w, v);
}



#ifdef BLOOD
void vertex() {
	BLOOD_BODY_VERTEX;
}
#endif

void fragment() {
	vec4 src = texture(albedo_tex, UV);
	vec3 c = src.rgb;

	float mx = max(c.r, max(c.g, c.b));
	float mn = min(c.r, min(c.g, c.b));
	float sat = (mx - mn) / max(mx, 1e-4);
	float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));



	float cloth = smoothstep(cloth_sat_lo, cloth_sat_hi, sat)
			* smoothstep(0.0, cloth_blue, c.b - c.r);


	vec2 uv = UV * camo_scale + vec2(camo_offset * 3.0, camo_offset * 7.0);
	vec2 warp = vec2(_fbm(uv * 1.7 + 11.3), _fbm(uv * 1.7 + 47.9)) - 0.5;
	uv += warp * camo_warp * 2.0;

	float n1 = _fbm(uv);
	float n2 = _fbm(uv * 2.30 + 31.7);
	float n3 = _fbm(uv * 4.10 + 7.13);
















	vec3 camo = camo_base;
	camo = mix(camo, camo_blotch, _edge(n1, 0.58));
	camo = mix(camo, camo_dark, _edge(n2, 0.66));
	camo = mix(camo, camo_light, _edge(n3, 0.72));







	float px = fwidth(uv.x) + fwidth(uv.y);
	vec3 flat_camo = mix(camo_base, camo_blotch, CAMO_COVER.x);
	flat_camo = mix(flat_camo, camo_dark, CAMO_COVER.y);
	flat_camo = mix(flat_camo, camo_light, CAMO_COVER.z);
	camo = mix(camo, flat_camo, clamp(px * 0.55 - 0.35, 0.0, 1.0));


	float cloth_shade = clamp(lum / cloth_level, 0.25, 2.0);
	float kit_lum = min(lum, gear_clip);
	float gear_shade = clamp((kit_lum + gear_lift) / (gear_level + gear_lift), 0.35, 2.2);

	vec3 out_cloth = camo * mix(1.0, cloth_shade, detail);
	vec3 out_gear = gear_tint * mix(1.0, gear_shade, detail);

	ALBEDO = mix(out_gear, out_cloth, cloth);


	if (edge_dark > 0.0) {
		float face = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
		float rim = pow(1.0 - face, edge_width);
		ALBEDO *= mix(1.0, 1.0 - edge_dark, rim);
	}
	AO = 1.0 - ambient_reject;
	AO_LIGHT_AFFECT = 0.0;

	ROUGHNESS = mix(roughness_val * 0.92, roughness_val, cloth);
	SPECULAR = specular_val;
	METALLIC = 0.0;

#ifdef BLOOD

	{
		vec3 b_alb = ALBEDO;
		float b_rough = ROUGHNESS;
		float b_spec = SPECULAR;
		blood_body(b_alb, b_rough, b_spec, 0.0, (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
		ALBEDO = b_alb;
		ROUGHNESS = b_rough;
		SPECULAR = b_spec;
	}
#endif

	if (use_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_depth;
	}
}
