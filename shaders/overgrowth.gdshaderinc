








uniform float overgrowth : hint_range(0.0, 1.0) = 0.0;
uniform vec3 moss_dark : source_color = vec3(0.12, 0.15, 0.07);
uniform vec3 moss_light : source_color = vec3(0.34, 0.38, 0.15);
uniform vec3 creeper_red : source_color = vec3(0.40, 0.14, 0.09);
uniform vec3 creeper_rust : source_color = vec3(0.50, 0.28, 0.11);
uniform vec3 creeper_green : source_color = vec3(0.17, 0.22, 0.09);




void overgrow(inout vec3 alb, inout float rough, float along, float y, float up, vec2 flat_p) {
	if (up > 0.6) {

		float pt = vnoise(flat_p * 0.27 + vec2(3.1, 1.7));
		float sp = vnoise(flat_p * 2.3 + vec2(9.0, 4.0));
		float fn = vnoise(flat_p * 7.1);
		float lie = smoothstep(0.48, 0.70, pt + (sp - 0.5) * 0.34 + (fn - 0.5) * 0.14) * overgrowth;
		alb = mix(alb, mix(moss_dark, moss_light, sp * 0.6 + fn * 0.4), lie * 0.82);
		rough = mix(rough, 1.0, lie);
		return;
	}
	float wob = vnoise(vec2(along * 0.31, 2.7));
	float fine = vnoise(vec2(along * 5.7, y * 5.1 + 1.3));
	float mid = vnoise(vec2(along * 1.45, y * 1.3 + 7.7));

	float reach = 0.35 + 3.1 * wob * wob;
	float foot = 1.0 - smoothstep(reach * 0.35, reach, y + (mid - 0.5) * 0.9);

	float line = smoothstep(0.58, 0.84, vnoise(vec2(along * 1.9, y * 0.045 + 5.0)));
	float runs = line * (0.40 + 0.60 * mid) * smoothstep(0.2, 2.5, y);
	float moss = clamp(foot * (0.50 + 0.85 * fine) + runs * 0.42 * (0.4 + fine * 0.9), 0.0, 1.0) * overgrowth;
	alb = mix(alb, mix(moss_dark, moss_light, clamp(fine * mid * 1.7, 0.0, 1.0)), moss * 0.86);

	float pc = vnoise(vec2(along * 0.115, 11.3));
	float grown = smoothstep(0.60, 0.86, pc);
	if (grown > 0.0) {
		float tall = 1.0 + 10.0 * grown * grown;
		float leaf = vnoise(vec2(along * 9.1, y * 9.1 + 21.0));
		float leaf2 = vnoise(vec2(along * 3.1, y * 3.1 + 2.0));
		float body = 1.0 - smoothstep(tall * 0.45, tall, y + (mid - 0.5) * 3.0 + (leaf2 - 0.5) * 1.6);
		body *= smoothstep(0.60, 0.74, pc + (leaf2 - 0.5) * 0.12);
		float on = smoothstep(0.26, 0.60, leaf * 0.55 + leaf2 * 0.32 + mid * 0.28) * body * overgrowth * 0.92;

		float h = fract(floor(along * 0.115) * 0.618);
		vec3 lc = mix(creeper_red, creeper_rust, smoothstep(0.25, 0.75, mid + (h - 0.5) * 0.7));
		lc = mix(lc, creeper_green, smoothstep(0.62, 0.82, vnoise(vec2(along * 0.9, y * 0.8 + 40.0))) * 0.8);
		alb = mix(alb, lc * (0.62 + 0.70 * leaf), on);
		rough = mix(rough, 0.85, on);
		moss = max(moss, on);
	}
	rough = mix(rough, 1.0, moss);
}
