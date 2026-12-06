shader_type canvas_item;















const int MAX_HOLES = 6;

uniform vec2 rect_size = vec2(1600.0, 900.0);
uniform vec4 holes[MAX_HOLES];
uniform int hole_count = 0;
uniform float dim : hint_range(0.0, 1.0) = 0.55;
uniform float feather : hint_range(0.0, 40.0) = 10.0;
uniform float radius : hint_range(0.0, 40.0) = 7.0;
uniform vec4 rim_color : source_color = vec4(0.86, 0.72, 0.42, 1.0);
uniform float rim_width : hint_range(0.0, 8.0) = 2.0;
uniform float time = 0.0;

float sd_round_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 p = UV * rect_size;
	float d = 1e6;
	for (int i = 0; i < MAX_HOLES; i++) {
		if (i >= hole_count) {
			break;
		}
		vec4 h = holes[i];
		float di = sd_round_box(p - (h.xy + h.zw * 0.5), h.zw * 0.5, radius);
		d = min(d, di);
	}

	float inside = hole_count > 0 ? 1.0 - smoothstep(0.0, feather, d) : 0.0;
	float shade = dim * (1.0 - inside);

	float pulse = 0.70 + 0.30 * sin(time * 3.6);
	float rim = hole_count > 0
		? (1.0 - smoothstep(rim_width, rim_width + 1.5, abs(d - rim_width * 0.5))) * pulse
		: 0.0;
	vec3 col = mix(vec3(0.0), rim_color.rgb, rim);
	COLOR = vec4(col, max(shade, rim * rim_color.a));
}
