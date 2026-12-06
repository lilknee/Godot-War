














global uniform float water_level;



float over_dry(sampler2D dtex, vec2 suv, mat4 inv_proj, mat4 inv_view) {
	float d = texture(dtex, suv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 v = inv_proj * vec4(vec3(suv, d) * 2.0 - 1.0, 1.0);
#else
	vec4 v = inv_proj * vec4(suv * 2.0 - 1.0, d, 1.0);
#endif
	float wy = (inv_view * vec4(v.xyz / v.w, 1.0)).y;
	return smoothstep(water_level - 0.25, water_level, wy);
}
