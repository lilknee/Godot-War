











uniform sampler2D sheet : source_color, filter_linear_mipmap;
uniform vec2 grid = vec2(8.0, 8.0);







uniform vec2 strip = vec2(0.0, 0.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;



uniform float ease = 1.35;





uniform float cell_pos = -1.0;



uniform float roll = 0.0;





uniform float cell_aspect = 1.0;
uniform float fade : hint_range(0.0, 1.0) = 1.0;




uniform bool billboard = true;



uniform bool upright = true;





uniform sampler2D flow_tex : filter_linear;
uniform bool has_flow = false;



uniform float flow_scale = 0.03;






uniform float flow_max : hint_range(0.0, 0.2) = 0.035;








uniform float blend : hint_range(0.0, 1.0) = 0.0;









float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}









float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}






float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * vnoise(p);

		p *= 2.03;
		amp *= 0.5;
	}
	return v;
}


vec2 cell_uv(vec2 uv, float i) {
	float col = mod(i, grid.x);
	float row = floor(i / grid.x);



	return (clamp(uv, 0.0, 1.0) + vec2(col, row)) / grid;
}

























void sheet_frames(vec2 uv, out vec2 uv0, out vec2 uv1, out float u) {
	float n = strip.y > 0.5 ? strip.y : grid.x * grid.y;
	float base = strip.y > 0.5 ? strip.x : 0.0;
	float pos = cell_pos >= 0.0 ? min(cell_pos, n - 1.0)
		: pow(clamp(progress, 0.0, 1.0), 1.0 / ease) * (n - 1.0);
	float k = floor(pos);
	u = pos - k;
	float f0 = base + k;
	float f1 = base + min(k + 1.0, n - 1.0);
	vec2 w0 = vec2(0.0);
	vec2 w1 = vec2(0.0);
	if (has_flow) {
		vec2 fwd = (texture(flow_tex, cell_uv(uv, f0)).rg * 2.0 - 1.0) * flow_scale;
		vec2 bwd = (texture(flow_tex, cell_uv(uv, f1)).ba * 2.0 - 1.0) * flow_scale;
		w0 = clamp(fwd * u, -vec2(flow_max), vec2(flow_max));
		w1 = clamp(bwd * (1.0 - u), -vec2(flow_max), vec2(flow_max));
	}



	u = mix(step(0.5, u), u, blend);
	uv0 = cell_uv(uv - w0, f0);
	uv1 = cell_uv(uv - w1, f1);
}




#define SHEET_FRAME(tex, uv0, uv1, u) mix(texture(tex, uv0), texture(tex, uv1), u)


vec2 rolled(vec2 uv) {
	float cs = cos(roll);
	float sn = sin(roll);

	vec2 p = (uv - 0.5) * vec2(cell_aspect, 1.0);
	vec2 r = vec2(dot(p, vec2(cs, -sn)), dot(p, vec2(sn, cs)));
	return vec2(r.x / cell_aspect, r.y) + 0.5;
}




vec2 aspect_uv(vec2 uv) {
	return vec2(uv.x * cell_aspect, uv.y);
}

























mat4 billboard_mv(mat4 view, mat4 inv_view, mat4 model, float swell, bool stand) {
	vec3 sx = vec3(length(model[0].xyz), length(model[1].xyz), length(model[2].xyz)) * swell;
	mat4 basis;
	if (stand) {


		vec3 f = vec3(inv_view[2].x, 0.0, inv_view[2].z);
		float l = length(f);

		f = l > 1e-4 ? f / l : vec3(0.0, 0.0, 1.0);
		vec3 up = vec3(0.0, 1.0, 0.0);
		vec3 r = normalize(cross(up, f));
		basis = mat4(vec4(r, 0.0), vec4(up, 0.0), vec4(f, 0.0), model[3]);
	} else {
		basis = mat4(inv_view[0], inv_view[1], inv_view[2], model[3]);
	}
	return view * basis * mat4(
		vec4(sx.x, 0.0, 0.0, 0.0),
		vec4(0.0, sx.y, 0.0, 0.0),
		vec4(0.0, 0.0, sx.z, 0.0),
		vec4(0.0, 0.0, 0.0, 1.0));
}








float proximity(float scene_z, float frag_z, float dist) {
	return smoothstep(0.0, 1.0, clamp((scene_z - frag_z) / max(dist, 1e-3), 0.0, 1.0));
}














vec3 blackbody(float k) {
	float t = clamp(k, 1000.0, 15000.0) / 100.0;
	vec3 c;
	c.r = t <= 66.0 ? 1.0
		: clamp(1.29293618606 * pow(t - 60.0, -0.1332047592), 0.0, 1.0);
	c.g = t <= 66.0
		? clamp(0.39008157876 * log(t) - 0.63184144378, 0.0, 1.0)
		: clamp(1.12989086089 * pow(t - 60.0, -0.0755148492), 0.0, 1.0);
	c.b = t >= 66.0 ? 1.0
		: (t <= 19.0 ? 0.0
			: clamp(0.54320678911 * log(t - 10.0) - 1.19625408914, 0.0, 1.0));
	return c;
}
