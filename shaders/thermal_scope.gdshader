shader_type canvas_item;
render_mode unshaded;




















uniform vec2 raster = vec2(1024.0, 576.0);


uniform float kick : hint_range(0.0, 1.0) = 0.0;

uniform float kick_jump : hint_range(0.0, 0.2) = 0.03;

uniform float blast : hint_range(0.0, 1.0) = 0.0;

uniform float time_s = 0.0;


uniform float world_lo : hint_range(0.0, 1.0) = 0.16;
uniform float world_span : hint_range(0.0, 1.0) = 0.40;

uniform float body_heat : hint_range(0.0, 1.0) = 0.90;
uniform float red_from : hint_range(0.0, 1.0) = 0.55;
uniform vec3 red_hot : source_color = vec3(0.98, 0.14, 0.10);

uniform float grain : hint_range(0.0, 0.2) = 0.045;
uniform float columns : hint_range(0.0, 0.1) = 0.012;

uniform float ring_r : hint_range(0.5, 1.5) = 1.02;
uniform float ring_soft : hint_range(0.01, 0.8) = 0.34;



uniform vec2 eye_off = vec2(0.0);

uniform float halo : hint_range(0.0, 1.0) = 0.35;

float lum(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}



vec2 heat_of(vec3 c) {
	float hot = clamp((c.b - c.g) * 1.35 - 0.18, 0.0, 1.0);
	float core = clamp(c.r / max(c.b, 0.02), 0.0, 1.0);
	float w = lum(c);
	float world = world_lo + world_span * smoothstep(0.0, 1.0, w);

	float fire = smoothstep(0.82, 1.0, max(c.r, c.g)) * step(c.b + 0.08, c.r);
	float h = mix(world, body_heat + (1.0 - body_heat) * core, hot);
	h = max(h, fire);
	return vec2(h, core * hot);
}

void fragment() {
	vec2 uv = UV;

	uv.y -= kick * kick_jump;
	uv.x += kick * 0.012 * sin(time_s * 61.0);
	vec2 px = 1.0 / raster;
	float spread = 1.0 + kick * 7.0;
	vec3 c0 = texture(TEXTURE, uv).rgb;
	vec3 c1 = texture(TEXTURE, uv + vec2(px.x, 0.0) * spread).rgb;
	vec3 c2 = texture(TEXTURE, uv - vec2(px.x, 0.0) * spread).rgb;
	vec3 c3 = texture(TEXTURE, uv + vec2(0.0, px.y) * spread * 2.0).rgb;
	vec3 c4 = texture(TEXTURE, uv - vec2(0.0, px.y) * spread * 2.0).rgb;
	vec2 h0 = heat_of(c0);
	vec2 hs = (heat_of(c1) + heat_of(c2) + heat_of(c3) + heat_of(c4)) * 0.25;

	vec2 h = mix(h0, hs, 0.35 + kick * 0.6);


	vec2 hb = vec2(0.0);
	for (int i = 0; i < 6; i++) {
		float a = float(i) * 1.0472 + 0.3;
		hb += heat_of(texture(TEXTURE, uv + vec2(cos(a), sin(a)) * px * 6.0).rgb);
	}
	hb /= 6.0;
	h.x = max(h.x, mix(h.x, hb.x, halo * smoothstep(0.55, 0.95, hb.x)));

	float heat = h.x;

	heat = max(heat, blast * smoothstep(0.45, 1.0, 1.0 - uv.y) * 0.9);

	vec2 cell = floor(uv * raster);
	float n = hash(cell + vec2(floor(time_s * 30.0) * 17.0, 0.0)) - 0.5;
	float col = hash(vec2(cell.x, 3.0)) - 0.5;
	heat += n * grain + col * columns;

	vec3 rgb = vec3(clamp(heat, 0.0, 1.0));

	float red = smoothstep(red_from, red_from + 0.3, h.y);
	rgb = mix(rgb, red_hot, red * 0.88);


	vec2 d = (UV - 0.5 - eye_off) * vec2(raster.x / raster.y, 1.0) * 2.0;
	float r = length(d) / (raster.x / raster.y);
	float ring = 1.0 - smoothstep(ring_r - ring_soft, ring_r, r * 1.08);
	float corner = 1.0 - smoothstep(0.55, 1.25, length(d) * 0.62);
	rgb *= ring * mix(0.55, 1.0, corner);
	COLOR = vec4(rgb, 1.0);
}
