










shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled,
	fog_disabled, skip_vertex_transform;

instance uniform float power = 1.0;
instance uniform float seed = 0.0;

uniform vec3 core_col : source_color = vec3(1.0, 0.95, 0.82);
uniform vec3 mid_col : source_color = vec3(1.0, 0.62, 0.22);
uniform vec3 tail_col : source_color = vec3(0.85, 0.22, 0.06);
uniform float brightness = 5.5;

varying vec2 v_uv;

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 ax = MODEL_MATRIX[1].xyz;
	float len = length(ax);
	ax = ax / max(len, 1e-4);
	float wid = length(MODEL_MATRIX[0].xyz);
	vec3 view = PROJECTION_MATRIX[3][3] > 0.5 ? INV_VIEW_MATRIX[2].xyz
		: normalize(INV_VIEW_MATRIX[3].xyz - origin);
	vec3 side = cross(ax, view);
	float sl = length(side);
	side = sl > 0.02 ? side / sl : normalize(cross(vec3(0.0, 1.0, 0.0), view) + vec3(1e-4, 0.0, 0.0));

	float t = TIME * 31.0 + seed * 13.0;
	float flick = 0.86 + 0.14 * sin(t) * sin(t * 1.7 + 1.3) + 0.08 * (hash11(floor(t)) - 0.5);
	float along = VERTEX.y + 0.5;
	vec3 w = origin + ax * (along * len * flick) + side * (VERTEX.x * wid);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	v_uv = vec2(UV.x, along);
}

void fragment() {
	float a = v_uv.y;
	float r = abs(v_uv.x - 0.5) * 2.0;


	float prof = mix(0.45, 1.0, smoothstep(0.0, 0.18, a)) * pow(max(1.0 - a, 0.0), 0.65);
	float body = smoothstep(prof, prof * 0.25, r);

	float diamonds = 0.75 + 0.25 * cos(a * 38.0 - TIME * 60.0);
	float coreness = smoothstep(0.55, 0.0, r / max(prof, 0.02)) * (1.0 - smoothstep(0.1, 0.6, a));
	vec3 col = mix(mix(mid_col, tail_col, smoothstep(0.35, 1.0, a)), core_col, coreness * diamonds);
	float intensity = body * (1.0 - smoothstep(0.55, 1.0, a) * 0.7) * power;

	ALBEDO = col * brightness * (0.55 + 0.45 * power);
	ALPHA = clamp(intensity, 0.0, 1.0);
}
