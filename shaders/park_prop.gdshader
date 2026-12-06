shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;











uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_rough : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_snow : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float has_tex = 1.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 flat_col : source_color = vec3(0.5);

uniform float tex_scale = 1.0;
uniform float metal = 0.0;
uniform float rough = 0.7;

uniform float snow_lie = 0.85;
uniform float glow = 0.0;

varying vec3 v_pos;
varying vec3 v_nrm;

void vertex() {
	v_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}



vec4 tri_alb(vec3 p, vec3 w) {
	return texture(tex_albedo, p.zy) * w.x + texture(tex_albedo, p.xz) * w.y + texture(tex_albedo, p.xy) * w.z;
}
float tri_rough(vec3 p, vec3 w) {
	return texture(tex_rough, p.zy).r * w.x + texture(tex_rough, p.xz).r * w.y + texture(tex_rough, p.xy).r * w.z;
}
vec3 tri_snow(vec3 p, vec3 w) {
	return (texture(tex_snow, p.zy) * w.x + texture(tex_snow, p.xz) * w.y + texture(tex_snow, p.xy) * w.z).rgb;
}

void fragment() {
	vec3 w = pow(abs(v_nrm), vec3(4.0));
	w /= max(w.x + w.y + w.z, 1e-4);
	vec3 p = v_pos * tex_scale;
	vec3 alb = flat_col;
	float r = rough;
	if (has_tex > 0.5) {
		alb = tri_alb(p, w).rgb * tint;
		r = clamp(tri_rough(p, w) * rough / 0.7, 0.05, 1.0);
	}
	vec3 snow = tri_snow(v_pos * 0.6, w);
	float lum = dot(snow, vec3(0.333));
	float s = smoothstep(0.42, 0.80, v_nrm.y + (lum - 0.85) * 1.2) * snow_lie;
	ALBEDO = mix(alb, snow * 1.02, s);
	ROUGHNESS = mix(r, 0.88, s);
	METALLIC = metal * (1.0 - s);
	SPECULAR = mix(0.35, 0.25, s);
	EMISSION = alb * glow;
}
