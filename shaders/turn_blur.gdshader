shader_type canvas_item;
render_mode blend_disabled, unshaded;


































uniform sampler2D screen_tex : hint_screen_texture, repeat_disable,
		filter_linear_mipmap;



uniform float sweep = 0.0;

uniform vec2 centre = vec2(0.5);


uniform float squash : hint_range(0.1, 1.0) = 0.57735;

uniform int taps : hint_range(2, 32) = 12;

uniform float seed = 0.0;

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 to_frame = vec2(1.0 / aspect, 1.0);

	vec2 g = (SCREEN_UV - centre) * vec2(aspect, 1.0);
	g.y /= squash;


	float run = length(vec2(-g.y, g.x * squash)) * abs(sweep) / SCREEN_PIXEL_SIZE.y;
	int n = max(taps, 2);
	float gap = run / float(n);
	float lod = log2(max(gap * 0.7, 1.0));

	float j = fract(52.9829189 * fract(dot(FRAGCOORD.xy + vec2(seed * 5.588238),
			vec2(0.06711056, 0.00583715))));

	float a0 = sweep * ((j / float(n)) - 0.5);
	float da = sweep / float(n);
	vec2 q = vec2(cos(a0) * g.x - sin(a0) * g.y, sin(a0) * g.x + cos(a0) * g.y);
	float cd = cos(da);
	float sd = sin(da);
	vec3 acc = vec3(0.0);
	float w = 0.0;
	for (int i = 0; i < n; i++) {
		vec2 uv = centre + vec2(q.x, q.y * squash) * to_frame;
		if (uv.x >= 0.0 && uv.y >= 0.0 && uv.x <= 1.0 && uv.y <= 1.0) {
			vec3 c = textureLod(screen_tex, uv, lod).rgb;
			acc += c * c;
			w += 1.0;
		}
		q = vec2(cd * q.x - sd * q.y, sd * q.x + cd * q.y);
	}
	vec3 col = w > 0.0 ? sqrt(acc / w) : textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
	COLOR = vec4(col, 1.0);
}
