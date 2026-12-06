shader_type spatial;
render_mode cull_disabled;




uniform vec4 base_color : source_color = vec4(0.04,0.22,0.6,1.0);



uniform float hoist_x = 5.25;
uniform float flag_w = 1.92;









uniform bool rifle = false;
uniform vec4 emblem_color : source_color = vec4(0.93, 0.93, 0.88, 1.0);
uniform vec2 flag_size = vec2(1.9, 1.15);
uniform vec2 emblem_at = vec2(0.50, 0.55);
uniform float emblem_scale = 0.66;





uniform bool star = false;
uniform vec2 star_at = vec2(0.5, 0.5);
uniform float star_r = 0.36;

float sd_box(vec2 p, vec2 c, vec2 h) {
	vec2 d = abs(p - c) - h;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

float sd_box_rot(vec2 p, vec2 c, vec2 h, float a) {
	vec2 q = p - c;
	float s = sin(a), co = cos(a);
	q = vec2(co * q.x + s * q.y, -s * q.x + co * q.y);
	vec2 d = abs(q) - h;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}



float sd_rifle(vec2 p) {
	float d = sd_box(p, vec2(0.02, 0.0), vec2(0.15, 0.036)) - 0.008;
	d = min(d, sd_box(p, vec2(0.36, 0.008), vec2(0.20, 0.014)));
	d = min(d, sd_box(p, vec2(0.235, 0.0), vec2(0.075, 0.03)) - 0.006);
	d = min(d, sd_box(p, vec2(0.545, 0.006), vec2(0.03, 0.011)));
	d = min(d, sd_box(p, vec2(0.46, 0.04), vec2(0.011, 0.028)));
	d = min(d, sd_box(p, vec2(0.11, 0.05), vec2(0.028, 0.013)));
	d = min(d, sd_box_rot(p, vec2(-0.32, -0.02), vec2(0.15, 0.03), -0.06) - 0.006);
	d = min(d, sd_box(p, vec2(-0.45, -0.03), vec2(0.03, 0.05)));
	d = min(d, sd_box_rot(p, vec2(0.05, -0.105), vec2(0.026, 0.075), 0.42) - 0.004);
	d = min(d, sd_box_rot(p, vec2(-0.11, -0.085), vec2(0.02, 0.055), -0.30) - 0.004);
	d = min(d, sd_box(p, vec2(0.0, -0.045), vec2(0.06, 0.012)));
	return d;
}



float sd_star5(vec2 p, float r, float rf) {
	const vec2 k1 = vec2(0.809016994375, -0.587785252292);
	const vec2 k2 = vec2(-0.809016994375, -0.587785252292);
	p.x = abs(p.x);
	p -= 2.0 * max(dot(k1, p), 0.0) * k1;
	p -= 2.0 * max(dot(k2, p), 0.0) * k2;
	p.x = abs(p.x);
	p.y -= r;
	vec2 ba = rf * vec2(-k1.y, k1.x) - vec2(0.0, 1.0);
	float h = clamp(dot(p, ba) / dot(ba, ba), 0.0, r);
	return length(p - ba * h) * sign(p.y * ba.x - p.x * ba.y);
}

void vertex() {
    float free_edge = clamp((VERTEX.x - hoist_x) / max(flag_w, 0.05), 0.0, 1.0);
    VERTEX.z += sin(TIME * 2.4 + VERTEX.x * 3.5 + VERTEX.y) * 0.10 * free_edge;
}

void fragment() {
    vec3 col = base_color.rgb;
    if (rifle) {

        float len = max(emblem_scale * flag_size.x, 0.05);
        vec2 p = vec2((UV.x - emblem_at.x) * flag_size.x, ((1.0 - UV.y) - emblem_at.y) * flag_size.y) / len;
        float d = sd_rifle(p);
        float aa = max(fwidth(p.x), fwidth(p.y)) * 0.9 + 0.003;
        col = mix(col, emblem_color.rgb, 1.0 - smoothstep(-aa, aa, d));
    }
    if (star) {
        vec2 q = vec2((UV.x - star_at.x) * flag_size.x, ((1.0 - UV.y) - star_at.y) * flag_size.y);
        float ds = sd_star5(q, star_r, 0.42);
        float qa = max(fwidth(q.x), fwidth(q.y)) * 0.9 + 0.003;
        col = mix(col, emblem_color.rgb, 1.0 - smoothstep(-qa, qa, ds));
    }
    ALBEDO = col;
    ROUGHNESS = 0.9;
}
