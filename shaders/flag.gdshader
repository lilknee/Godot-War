shader_type spatial;



render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
































uniform vec3 team_col : source_color = vec3(0.24, 0.62, 1.0);
uniform bool star_insignia = false;
uniform float rough : hint_range(0.0, 1.0) = 0.88;


uniform float amp = 0.16;
uniform float waves = 1.55;
uniform float speed = 3.4;


uniform float ramp_pow = 1.5;
uniform float twist = 0.55;


uniform float gust = 0.35;
uniform float gust_period = 5.7;


uniform float weave : hint_range(0.0, 1.0) = 0.10;
uniform float wear : hint_range(0.0, 1.0) = 0.45;
uniform float band : hint_range(0.0, 1.0) = 1.0;
uniform float translucency : hint_range(0.0, 1.0) = 0.42;

varying float v_shade;





vec3 cloth(vec2 uv, float t) {
	float swell = 1.0 + gust * sin(t * TAU / max(gust_period, 0.5));
	float ramp = pow(uv.x, ramp_pow);
	float dramp = ramp_pow * pow(max(uv.x, 0.0001), ramp_pow - 1.0);
	float k = waves * TAU;
	float ph = uv.x * k - t * speed;

	float w = sin(ph) * 0.66 + sin(ph * 1.87 + 0.9) * 0.34;
	float dw = (cos(ph) * 0.66 + 1.87 * cos(ph * 1.87 + 0.9) * 0.34) * k;



	float tw = (uv.y - 0.5) * twist * sin(ph * 0.85 + 0.4);
	float dtw_du = (uv.y - 0.5) * twist * cos(ph * 0.85 + 0.4) * 0.85 * k;
	float dtw_dv = twist * sin(ph * 0.85 + 0.4);

	float a = amp * swell;
	return vec3((w + tw) * ramp * a,
		((dw + dtw_du) * ramp + (w + tw) * dramp) * a,
		dtw_dv * ramp * a);
}

void vertex() {
	vec3 c = cloth(UV, TIME);
	VERTEX.z += c.x;


	VERTEX.x -= pow(UV.x, ramp_pow) * amp * amp * 2.4;





	NORMAL = normalize(vec3(-c.y, -c.z, 1.0));




	v_shade = clamp(1.0 - abs(c.y) * 0.35, 0.55, 1.0);
}

void fragment() {
	vec2 uv = UV;
	vec3 col = team_col;

	if (star_insignia) {
		vec2 p = (uv - vec2(0.55, 0.5)) * vec2(1.6, 1.0);
		bool inside = false;
		for (int i = 0; i < 10; i++) {
			float a = float(i) * TAU / 10.0 - PI * 0.5;
			float b = float(i+1) * TAU / 10.0 - PI * 0.5;
			vec2 va = vec2(cos(a),sin(a)) * (i % 2 == 0 ? 0.34 : 0.145);
			vec2 vb = vec2(cos(b),sin(b)) * (i % 2 == 0 ? 0.145 : 0.34);
			if ((va.y > p.y) != (vb.y > p.y)) {
				if (p.x < (vb.x-va.x)*(p.y-va.y)/(vb.y-va.y)+va.x) {
					inside = !inside;
				}
			}
		}
		float ring = 1.0 - smoothstep(0.008,0.018,abs(length(p)-0.395));
		col = mix(col,vec3(0.9),max(inside ? 1.0 : 0.0,ring));
	} else if (band > 0.5) {



		float hoist = step(uv.x, 0.16);
		float bar = step(0.42, uv.y) * step(uv.y, 0.58) * step(0.22, uv.x);
		float canton = step(0.20, uv.x) * step(uv.x, 0.36)
			* step(0.66, uv.y) * step(uv.y, 0.86);
		col = mix(col, team_col * 0.45, hoist);
		col = mix(col, mix(team_col, vec3(1.0), 0.72), bar);
		col = mix(col, mix(team_col, vec3(1.0), 0.45), canton);
	}



	float wv = sin(uv.x * 260.0) * 0.5 + sin(uv.y * 190.0) * 0.5;
	col *= 1.0 + wv * weave * 0.12;



	float f = smoothstep(0.45, 1.0, uv.x);
	col = mix(col, mix(col, vec3(0.78, 0.74, 0.66), 0.55), wear * f);









	float tear = 0.985 - 0.02 * (sin(uv.y * 47.0) * 0.5 + 0.5)
		- 0.012 * (sin(uv.y * 113.0 + 1.3) * 0.5 + 0.5);
	ALPHA = step(uv.x, tear);
	ALPHA_SCISSOR_THRESHOLD = 0.5;

	ALBEDO = col * v_shade;
	ROUGHNESS = rough;
	SPECULAR = 0.22;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	BACKLIGHT = col * translucency;
}
