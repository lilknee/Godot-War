


shader_type sky;




uniform float far_window = 1.2;


uniform float candle_glow = 0.3;

void sky() {
	vec3 d = EYEDIR;
	vec3 c = mix(vec3(0.030, 0.021, 0.015), vec3(0.050, 0.040, 0.032), smoothstep(-0.3, 0.7, d.y));
	c += vec3(1.0, 0.86, 0.66) * pow(max(d.y, 0.0), 24.0) * 3.0;
	float win = smoothstep(0.86, 0.95, dot(normalize(vec3(-0.62, 0.30, 0.72)), d));
	c += vec3(0.42, 0.52, 0.72) * win * 0.9;
	c += vec3(1.0, 0.55, 0.25) * smoothstep(0.80, 1.0, dot(normalize(vec3(0.9, 0.15, 0.0)), d)) * candle_glow;
	c += vec3(0.60, 0.65, 0.74) * smoothstep(0.78, 0.96, dot(normalize(vec3(-0.55, 0.50, -0.67)), d)) * far_window;
	COLOR = c;
}
