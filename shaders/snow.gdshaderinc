
































group_uniforms snow;




uniform float snow_amount : hint_range(0.0, 1.0) = 0.0;



uniform float snow_gloss : hint_range(0.05, 1.0) = 0.58;






uniform float snow_sparkle : hint_range(0.0, 1.0) = 0.30;
uniform float snow_sparkle_scale : hint_range(1.0, 40.0) = 7.0;



uniform float snow_sparkle_bite : hint_range(0.5, 0.999) = 0.94;



uniform vec3 snow_shade_tint : source_color = vec3(0.74, 0.83, 1.0);
uniform float snow_shade : hint_range(0.0, 1.0) = 0.45;



















uniform float snow_bank : hint_range(0.0, 2.0) = 0.85;


uniform float snow_bank_soft : hint_range(0.05, 1.0) = 0.45;

uniform float snow_creep : hint_range(0.0, 1.0) = 0.38;
uniform float snow_creep_scale : hint_range(0.1, 8.0) = 1.6;





uniform float snow_relief : hint_range(0.0, 3.0) = 1.35;

group_uniforms;






vec3 snow_albedo(vec3 col, float lay, float shape, vec3 world_p) {
	if (snow_amount <= 0.0 || lay <= 0.001) {
		return col;
	}
	float k = lay * snow_amount;


	col *= mix(vec3(1.0), snow_shade_tint,
			snow_shade * k * (1.0 - clamp(shape, 0.0, 1.0)));




	float g = hash12(floor(world_p.xz * snow_sparkle_scale) + 0.5);
	float lit = smoothstep(snow_sparkle_bite, 1.0, g);
	return col + lit * snow_sparkle * k;
}










float snow_creep_at(float lay, float swept, vec3 world_p) {
	if (snow_amount <= 0.0 || swept <= 0.001) {
		return lay;
	}


	float f = fbm2(world_p.xz * snow_creep_scale) * 0.5 + 0.5;
	float finger = smoothstep(0.52, 0.86, f) * snow_creep * snow_amount;


	return clamp(lay + finger * swept * (1.0 - swept * 0.65), 0.0, 1.0);
}








float snow_edge(float swept) {
	if (snow_amount <= 0.0) {
		return 0.0;
	}
	float b = swept * (1.0 - swept) * 4.0;
	return pow(clamp(b, 0.0, 1.0), 1.0 / max(snow_bank_soft, 0.05))
		* snow_bank * snow_amount;
}






float snow_rough(float r, float lay) {
	if (snow_amount <= 0.0) {
		return r;
	}
	return mix(r, snow_gloss, clamp(lay * snow_amount, 0.0, 1.0));
}
