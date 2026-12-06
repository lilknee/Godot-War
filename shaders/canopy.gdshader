





shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_disabled;

uniform float breathe = 0.09;



uniform float translucency = 0.6;

uniform vec4 squad_col[20];

varying vec3 cloth;

varying float sheer;

void vertex() {
	float open = INSTANCE_CUSTOM.r;
	float phase = INSTANCE_CUSTOM.g * 6.2831;

	float line = step(1.5, UV.y);
	float hem = clamp(UV.y, 0.0, 1.0);
	float wave = sin(TIME * 2.4 + phase + UV.x * 25.13) * 0.5 + 0.5;
	float w = breathe * hem * hem * wave * (1.0 - line);
	vec3 p = VERTEX;
	p.xz *= 1.0 - w;
	p.y += w * 0.8;

	float r = mix(0.16, 1.0, open);
	if (line < 0.5) {
		p.xz *= r;
		p.y = mix(p.y + 2.0 * (1.0 - hem), p.y, open);
	} else {
		float up = clamp(p.y / 6.2, 0.0, 1.0);
		p.xz *= mix(1.0, r, up);
	}


	vec3 base = COLOR.rgb;
	vec3 trod = vec3(0.26, 0.28, 0.21);
	int sq = int(INSTANCE_CUSTOM.a * 32.0 + 0.5) - 1;
	if (sq >= 0 && sq < 20 && line < 0.5) {
		base = squad_col[sq].rgb * dot(COLOR.rgb, vec3(1.0));
		trod = base * 0.62;
	}
	float lying = INSTANCE_CUSTOM.b;
	cloth = base;
	sheer = (1.0 - line) * (1.0 - lying);
	if (lying > 0.0) {
		if (line < 0.5) {
			float a = atan(VERTEX.z, VERTEX.x);
			float n = sin(a * 3.0 + phase) * 0.5 + sin(a * 5.0 + phase * 2.3) * 0.3;
			p.xz *= mix(1.0, 0.72 + 0.28 * n, lying * hem);
		} else {

			p.y = mix(p.y, 6.2, lying);
		}

		cloth = mix(base, trod, lying) * (1.0 - 0.1 * sin(p.x * 1.3 + phase) * sin(p.z * 1.1));
		NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), lying));
	}
	VERTEX = p;
}

void fragment() {
	ALBEDO = cloth;
	ROUGHNESS = 0.92;
	BACKLIGHT = cloth * translucency * sheer;
}
