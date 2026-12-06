shader_type canvas_item;















uniform float power : hint_range(0.0, 1.0) = 1.0;
uniform float snow : hint_range(0.0, 1.0) = 0.1;
uniform float clock = 0.0;
uniform float level : hint_range(0.0, 1.0) = 0.0;

uniform float rows = 144.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}


float rounded(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 c = UV - 0.5;

	float r2 = dot(c, c);
	vec2 bent = c * (1.0 + 0.085 * r2);

	float edge = rounded(bent, vec2(0.5, 0.5), 0.07);
	float lit = 1.0 - smoothstep(-0.012, 0.0, edge);

	float wide = smoothstep(0.0, 0.2, power);
	float tall = smoothstep(0.16, 1.0, power);
	vec2 q = vec2(bent.x / max(wide, 0.012), bent.y / max(tall, 0.006)) + 0.5;
	float inside = step(0.0, q.x) * step(q.x, 1.0) * step(0.0, q.y) * step(q.y, 1.0);
	float tick = mod(floor(clock * 30.0), 977.0);

	float row = floor(q.y * rows * 0.5);
	float knock = hash(vec2(row, tick));
	q.x += (knock - 0.5) * (0.0016 + 0.03 * snow * snow) * step(0.86 - 0.5 * snow, knock);

	float band = 1.0 - smoothstep(0.0, 0.09, abs(fract(q.y * 0.6 - clock * 0.14) - 0.5));
	q.x += band * 0.0025;

	float split = 0.0016 + 0.006 * r2;
	vec3 col;
	col.r = texture(TEXTURE, q + vec2(split, 0.0)).r;
	col.g = texture(TEXTURE, q).g;
	col.b = texture(TEXTURE, q - vec2(split, 0.0)).b;

	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(l), col, 0.34);
	col *= vec3(0.9, 0.99, 1.0);
	col = pow(max(col, vec3(0.0)), vec3(1.12));
	col = col * (0.92 + 0.12 * level) + vec3(0.028, 0.032, 0.034);

	col *= 0.84 + 0.16 * sin(FRAGCOORD.y * 2.0943951);

	float n = hash(floor(FRAGCOORD.xy / 1.5) + vec2(tick * 7.13, tick * 3.71));
	col = mix(col, vec3(0.08 + n * 0.82), snow);
	col += (n - 0.5) * 0.045;
	col += band * 0.022;

	col *= mix(0.42, 1.0, smoothstep(0.78, 0.22, length(c * vec2(1.0, 1.2))));

	col *= 0.975 + 0.025 * hash(vec2(tick, 3.0));

	col += vec3(0.55, 0.6, 0.62) * (1.0 - tall) * wide;

	col += 0.035 * (1.0 - smoothstep(0.0, 0.55, length(UV - vec2(0.17, 0.08))));
	col *= inside;

	col = mix(vec3(0.012, 0.013, 0.014), col, lit);
	COLOR = vec4(col, 1.0) * tint;
}
